package com.zombified.game

import android.app.Activity
import android.os.Bundle
import com.google.ads.mediation.admob.AdMobAdapter
import com.google.android.gms.ads.AdError
import com.google.android.gms.ads.AdRequest
import com.google.android.gms.ads.FullScreenContentCallback
import com.google.android.gms.ads.LoadAdError
import com.google.android.gms.ads.MobileAds
import com.google.android.gms.ads.interstitial.InterstitialAd
import com.google.android.gms.ads.interstitial.InterstitialAdLoadCallback
import com.google.android.gms.ads.rewarded.RewardedAd
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback
import io.flutter.plugin.common.MethodChannel

/**
 * Google Mobile Ads (AdMob) manager for Zombified.
 *
 * Uses Google's official test Ad Unit IDs by default. Replace with your
 * production AdMob Unit IDs before publishing live ad revenue.
 */
class AdsManager(private val activity: Activity) {

    companion object {
        // Google official test Ad Unit IDs
        const val REWARDED_AD_UNIT_ID = "ca-app-pub-3940256099942544/5224354917"
        const val INTERSTITIAL_AD_UNIT_ID = "ca-app-pub-3940256099942544/1033173712"
    }

    private var rewardedAd: RewardedAd? = null
    private var interstitialAd: InterstitialAd? = null
    private var personalizedAds: Boolean = true
    private var isLoadingRewarded = false
    private var isLoadingInterstitial = false

    fun initialize(personalized: Boolean) {
        personalizedAds = personalized
        MobileAds.initialize(activity) {
            loadRewardedAd()
            loadInterstitialAd()
        }
    }

    fun setPersonalizedAds(personalized: Boolean) {
        personalizedAds = personalized
        rewardedAd = null
        interstitialAd = null
        loadRewardedAd()
        loadInterstitialAd()
    }

    private fun buildAdRequest(): AdRequest {
        val builder = AdRequest.Builder()
        if (!personalizedAds) {
            val extras = Bundle().apply { putString("npa", "1") }
            builder.addNetworkExtrasBundle(AdMobAdapter::class.java, extras)
        }
        return builder.build()
    }

    fun loadRewardedAd() {
        if (rewardedAd != null || isLoadingRewarded) return
        isLoadingRewarded = true
        RewardedAd.load(
            activity,
            REWARDED_AD_UNIT_ID,
            buildAdRequest(),
            object : RewardedAdLoadCallback() {
                override fun onAdLoaded(ad: RewardedAd) {
                    rewardedAd = ad
                    isLoadingRewarded = false
                }

                override fun onAdFailedToLoad(error: LoadAdError) {
                    rewardedAd = null
                    isLoadingRewarded = false
                }
            }
        )
    }

    fun loadInterstitialAd() {
        if (interstitialAd != null || isLoadingInterstitial) return
        isLoadingInterstitial = true
        InterstitialAd.load(
            activity,
            INTERSTITIAL_AD_UNIT_ID,
            buildAdRequest(),
            object : InterstitialAdLoadCallback() {
                override fun onAdLoaded(ad: InterstitialAd) {
                    interstitialAd = ad
                    isLoadingInterstitial = false
                }

                override fun onAdFailedToLoad(error: LoadAdError) {
                    interstitialAd = null
                    isLoadingInterstitial = false
                }
            }
        )
    }

    fun isRewardedReady(): Boolean = rewardedAd != null

    fun showRewardedAd(result: MethodChannel.Result) {
        val ad = rewardedAd
        if (ad == null) {
            loadRewardedAd()
            result.success(false)
            return
        }

        var earnedReward = false
        var replied = false

        ad.fullScreenContentCallback = object : FullScreenContentCallback() {
            override fun onAdDismissedFullScreenContent() {
                rewardedAd = null
                loadRewardedAd()
                if (!replied) {
                    replied = true
                    result.success(earnedReward)
                }
            }

            override fun onAdFailedToShowFullScreenContent(adError: AdError) {
                rewardedAd = null
                loadRewardedAd()
                if (!replied) {
                    replied = true
                    result.success(false)
                }
            }
        }

        ad.show(activity) {
            earnedReward = true
        }
    }

    fun showInterstitialAd(result: MethodChannel.Result) {
        val ad = interstitialAd
        if (ad == null) {
            loadInterstitialAd()
            result.success(false)
            return
        }

        var replied = false
        ad.fullScreenContentCallback = object : FullScreenContentCallback() {
            override fun onAdDismissedFullScreenContent() {
                interstitialAd = null
                loadInterstitialAd()
                if (!replied) {
                    replied = true
                    result.success(true)
                }
            }

            override fun onAdFailedToShowFullScreenContent(adError: AdError) {
                interstitialAd = null
                loadInterstitialAd()
                if (!replied) {
                    replied = true
                    result.success(false)
                }
            }
        }

        ad.show(activity)
    }
}
