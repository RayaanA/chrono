package com.chrono.chrono

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.net.Uri
import android.widget.Button
import android.widget.ImageButton
import android.widget.VideoView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.media3.common.Effect
import androidx.media3.common.MediaItem
import androidx.media3.effect.RgbAdjustment
import androidx.media3.effect.ScaleAndRotateTransformation
import androidx.media3.effect.VideoCompositor
import androidx.media3.transformer.Effects
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.Transformer
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import android.util.Log

import java.io.File

class VideoEditorActivity : AppCompatActivity() {


    private lateinit var videoView: VideoView
    private var selectedFilter: Filter? = null
    private val filters = FiltersRepository.getFilters()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_video_editor)

        val inputPath = intent.getStringExtra("inputPath") ?: return
        val outputFilePath = File(filesDir, "edited_video.mp4").absolutePath

        videoView = findViewById(R.id.videoView)
        videoView.setVideoURI(Uri.parse(inputPath))
        videoView.start()


        Log.d("Filters", "Filters List: $filters")
        val recyclerView: RecyclerView = findViewById(R.id.recyclerView)
        recyclerView.layoutManager = LinearLayoutManager(this, LinearLayoutManager.HORIZONTAL, false)
        recyclerView.adapter = FiltersAdapter(filters) { filter ->
            selectedFilter = filter
            applyPreviewFilter(filter, inputPath)
        }

        val saveButton: ImageButton = findViewById(R.id.saveButton)
        saveButton.setOnClickListener {
            saveVideoWithFilter(inputPath, outputFilePath)
        }
    }

    private fun applyPreviewFilter(filter: Filter, inputPath: String) {
        // Apply filter to the video preview
        // In real apps, you may need to use Media3's `ExoPlayer` with a custom renderer
        videoView.setVideoURI(Uri.parse(inputPath)) // Simulating a simple re-preview
        videoView.start()
    }

    private fun saveVideoWithFilter(inputPath: String, outputFilePath: String) {
        if (selectedFilter == null) {
            Toast.makeText(this, "Please select a filter before saving.", Toast.LENGTH_SHORT).show()
            return
        }

        processVideo(inputPath, outputFilePath)
    }


    private fun processVideo(inputPath: String, outputPath: String) {
        val mediaItem = MediaItem.Builder()
            .setUri(inputPath)
            .build()

        // Build a list of video effects based on selected filters
        val videoEffects = mutableListOf<Effect>()
        selectedFilter?.let {
            // Check if the filter has a valid RgbAdjustment or any other video effect
            it.effects?.let { effect ->
                videoEffects.add(effect)  // Add the effect to the list
            }
        }

        // Add any other effects you want to apply (e.g., rotation, brightness)
        val rotateEffect = ScaleAndRotateTransformation.Builder().setRotationDegrees(90f).build()
        videoEffects.add(rotateEffect)

        val editedMediaItem = EditedMediaItem.Builder(mediaItem)
            .setEffects(Effects(listOf(), videoEffects))
            .build()

        val transformer = Transformer.Builder(this)
            .addListener(object : Transformer.Listener {
                fun onTransformationCompleted(inputMediaItem: MediaItem, outputPath: String) {
                    val resultIntent = Intent().putExtra("outputPath", outputPath)
                    setResult(Activity.RESULT_OK, resultIntent)
                    finish()
                }

                override fun onTransformationError(inputMediaItem: MediaItem, exception: Exception) {
                    Toast.makeText(this@VideoEditorActivity, "Error editing video: ${exception.message}", Toast.LENGTH_SHORT).show()
                }
            })
            .build()

        transformer.start(editedMediaItem, outputPath)
    }
}
