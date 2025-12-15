package com.chrono.chrono

import androidx.media3.effect.RgbAdjustment

data class Filter(val name: String, val effects: RgbAdjustment?) {
    //val effects: RgbAdjustment
}

object FiltersRepository {
    fun getFilters(): List<Filter> = listOf(
        Filter("None", null), // Default, no effect applied
        Filter("Sepia", createSepiaEffect()),
        Filter("Grayscale", createGrayscaleEffect()),
        Filter("Brightness Up", createBrightnessAdjustment(1.2f)),
        Filter("Brightness Down", createBrightnessAdjustment(0.8f)),
        Filter("Custom Color Boost", createColorBoostEffect(1.5f, 1.2f, 1.0f))
    )

    private fun createSepiaEffect(): RgbAdjustment {
        return RgbAdjustment.Builder()
            .setRedScale(1.2f)
            .setGreenScale(1.0f)
            .setBlueScale(0.8f)
            .build()
    }

    private fun createGrayscaleEffect(): RgbAdjustment {
        // Grayscale effect can be achieved by setting all channels equally
        return RgbAdjustment.Builder()
            .setRedScale(0.6f) // Adjust to make it more neutral
            .setGreenScale(0.6f)
            .setBlueScale(0.6f)
            .build()
    }
    private fun createBrightnessAdjustment(factor: Float): RgbAdjustment {
        return RgbAdjustment.Builder()
            .setRedScale(factor)
            .setGreenScale(factor)
            .setBlueScale(factor)
            .build()
    }

    private fun createColorBoostEffect(redFactor: Float, greenFactor: Float, blueFactor: Float): RgbAdjustment {
        return RgbAdjustment.Builder()
            .setRedScale(redFactor)
            .setGreenScale(greenFactor)
            .setBlueScale(blueFactor)
            .build()
    }
}
