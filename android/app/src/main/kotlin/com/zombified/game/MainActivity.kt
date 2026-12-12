package com.zombified.game

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val billingChannelName = "com.zombified.game/billing"
    private val adsChannelName = "com.zombified.game/ads"

    private var billingManager: BillingManager? = null
    private var adsManager: AdsManager? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val billingChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, billingChannelName)
        billingManager = BillingManager(this, billingChannel).also {
            it.startConnection()
        }

        billingChannel.setMethodCallHandler { call, result ->
            val manager = billingManager ?: run {
                result.error("NO_BILLING", "BillingManager not initialized", null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "queryProducts" -> {
                    manager.queryProducts { products ->
                        runOnUiThread { result.success(products) }
                    }
                }
                "purchase" -> {
                    val productId = call.argument<String>("productId")
                    if (productId.isNullOrBlank()) {
                        result.error("INVALID_ARG", "productId required", null)
                    } else {
                        manager.launchPurchase(this, productId, result)
                    }
                }
                "restorePurchases" -> {
                    manager.queryExistingPurchases { restored ->
                        runOnUiThread { result.success(restored) }
                    }
                }
                else -> result.notImplemented()
            }
        }

        val adsChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, adsChannelName)
        adsManager = AdsManager(this).also {
            it.initialize(personalized = true)
        }

        adsChannel.setMethodCallHandler { call, result ->
            val manager = adsManager ?: run {
                result.error("NO_ADS", "AdsManager not initialized", null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "isRewardedReady" -> result.success(manager.isRewardedReady())
                "preloadAds" -> {
                    manager.loadRewardedAd()
                    manager.loadInterstitialAd()
                    result.success(true)
                }
                "showRewardedAd" -> manager.showRewardedAd(result)
                "showInterstitialAd" -> manager.showInterstitialAd(result)
                "setPersonalizedAds" -> {
                    val personalized = call.argument<Boolean>("personalized") ?: true
                    manager.setPersonalizedAds(personalized)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        billingManager?.destroy()
        super.onDestroy()
    }
}
