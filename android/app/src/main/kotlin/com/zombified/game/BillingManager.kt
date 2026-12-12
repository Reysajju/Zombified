package com.zombified.game

import android.app.Activity
import android.content.Context
import com.android.billingclient.api.AcknowledgePurchaseParams
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.ConsumeParams
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import io.flutter.plugin.common.MethodChannel

/**
 * Google Play Billing Library 8.0.0 manager.
 *
 * Handles:
 * - remove_ads (non-consumable)
 * - extra_lives_5 (consumable)
 * - starter_pack (consumable / bundle)
 */
class BillingManager(
    private val context: Context,
    private val channel: MethodChannel
) : PurchasesUpdatedListener {

    companion object {
        const val PRODUCT_REMOVE_ADS = "remove_ads"
        const val PRODUCT_EXTRA_LIVES_5 = "extra_lives_5"
        const val PRODUCT_STARTER_PACK = "starter_pack"

        val ALL_PRODUCTS = listOf(
            PRODUCT_REMOVE_ADS,
            PRODUCT_EXTRA_LIVES_5,
            PRODUCT_STARTER_PACK
        )
    }

    private var billingClient: BillingClient = BillingClient.newBuilder(context)
        .setListener(this)
        .enablePendingPurchases(
            PendingPurchasesParams.newBuilder()
                .enableOneTimeProducts()
                .build()
        )
        .build()

    private var isConnected = false
    private val productDetailsMap = mutableMapOf<String, ProductDetails>()

    fun startConnection(onReady: (() -> Unit)? = null) {
        if (isConnected && billingClient.isReady) {
            onReady?.invoke()
            return
        }
        billingClient.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(billingResult: BillingResult) {
                if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                    isConnected = true
                    queryProducts()
                    queryExistingPurchases()
                    onReady?.invoke()
                }
            }

            override fun onBillingServiceDisconnected() {
                isConnected = false
            }
        })
    }

    fun queryProducts(resultCallback: ((List<Map<String, Any>>) -> Unit)? = null) {
        if (!billingClient.isReady) {
            startConnection { queryProducts(resultCallback) }
            return
        }
        val products = ALL_PRODUCTS.map { id ->
            QueryProductDetailsParams.Product.newBuilder()
                .setProductId(id)
                .setProductType(BillingClient.ProductType.INAPP)
                .build()
        }
        val params = QueryProductDetailsParams.newBuilder()
            .setProductList(products)
            .build()

        billingClient.queryProductDetailsAsync(params) { billingResult, queryProductDetailsResult ->
            if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                val list = queryProductDetailsResult.productDetailsList
                val mapped = mutableListOf<Map<String, Any>>()
                for (details in list) {
                    productDetailsMap[details.productId] = details
                    val offer = details.oneTimePurchaseOfferDetails
                    mapped.add(
                        mapOf(
                            "id" to details.productId,
                            "title" to details.title,
                            "description" to details.description,
                            "price" to (offer?.formattedPrice ?: "")
                        )
                    )
                }
                resultCallback?.invoke(mapped)
            } else {
                resultCallback?.invoke(emptyList())
            }
        }
    }

    fun launchPurchase(activity: Activity, productId: String, result: MethodChannel.Result) {
        if (!billingClient.isReady) {
            startConnection {
                if (!billingClient.isReady) {
                    result.error("BILLING_UNAVAILABLE", "Play Billing is not ready.", null)
                } else {
                    launchPurchase(activity, productId, result)
                }
            }
            return
        }

        val details = productDetailsMap[productId]
        if (details == null) {
            queryProducts {
                val refreshed = productDetailsMap[productId]
                if (refreshed == null) {
                    activity.runOnUiThread {
                        result.error(
                            "PRODUCT_NOT_FOUND",
                            "Product '$productId' not found in Play Console.",
                            null
                        )
                    }
                } else {
                    activity.runOnUiThread {
                        startFlow(activity, refreshed, result)
                    }
                }
            }
            return
        }
        startFlow(activity, details, result)
    }

    private fun startFlow(activity: Activity, details: ProductDetails, result: MethodChannel.Result) {
        val productParams = BillingFlowParams.ProductDetailsParams.newBuilder()
            .setProductDetails(details)
            .build()
        val flowParams = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(listOf(productParams))
            .build()
        val res = billingClient.launchBillingFlow(activity, flowParams)
        if (res.responseCode == BillingClient.BillingResponseCode.OK) {
            result.success(true)
        } else {
            result.error("PURCHASE_FAILED", res.debugMessage, res.responseCode)
        }
    }

    fun queryExistingPurchases(resultCallback: ((List<String>) -> Unit)? = null) {
        if (!billingClient.isReady) {
            startConnection { queryExistingPurchases(resultCallback) }
            return
        }
        val params = QueryPurchasesParams.newBuilder()
            .setProductType(BillingClient.ProductType.INAPP)
            .build()
        billingClient.queryPurchasesAsync(params) { billingResult, purchases ->
            if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                val restored = mutableListOf<String>()
                for (purchase in purchases) {
                    if (purchase.purchaseState == Purchase.PurchaseState.PURCHASED) {
                        handlePurchase(purchase)
                        restored.addAll(purchase.products)
                    }
                }
                resultCallback?.invoke(restored)
            } else {
                resultCallback?.invoke(emptyList())
            }
        }
    }

    override fun onPurchasesUpdated(billingResult: BillingResult, purchases: MutableList<Purchase>?) {
        if (billingResult.responseCode == BillingClient.BillingResponseCode.OK && purchases != null) {
            for (purchase in purchases) {
                handlePurchase(purchase)
            }
        } else if (billingResult.responseCode == BillingClient.BillingResponseCode.USER_CANCELED) {
            channel.invokeMethod("onPurchaseCancelled", null)
        } else {
            channel.invokeMethod(
                "onPurchaseError",
                mapOf("code" to billingResult.responseCode, "message" to billingResult.debugMessage)
            )
        }
    }

    private fun handlePurchase(purchase: Purchase) {
        if (purchase.purchaseState != Purchase.PurchaseState.PURCHASED) return

        val isConsumable = purchase.products.any {
            it == PRODUCT_EXTRA_LIVES_5 || it == PRODUCT_STARTER_PACK
        }

        if (isConsumable) {
            val consumeParams = ConsumeParams.newBuilder()
                .setPurchaseToken(purchase.purchaseToken)
                .build()
            billingClient.consumeAsync(consumeParams) { res, _ ->
                if (res.responseCode == BillingClient.BillingResponseCode.OK) {
                    notifyFlutterPurchase(purchase.products)
                }
            }
        } else if (!purchase.isAcknowledged) {
            val ackParams = AcknowledgePurchaseParams.newBuilder()
                .setPurchaseToken(purchase.purchaseToken)
                .build()
            billingClient.acknowledgePurchase(ackParams) { res ->
                if (res.responseCode == BillingClient.BillingResponseCode.OK) {
                    notifyFlutterPurchase(purchase.products)
                }
            }
        } else {
            notifyFlutterPurchase(purchase.products)
        }
    }

    private fun notifyFlutterPurchase(products: List<String>) {
        if (context is Activity) {
            context.runOnUiThread {
                channel.invokeMethod("onPurchaseCompleted", mapOf("products" to products))
            }
        }
    }

    fun destroy() {
        if (billingClient.isReady) {
            billingClient.endConnection()
        }
    }
}
