package com.chrono.chrono

import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.recyclerview.widget.RecyclerView
import android.util.Log


class FiltersAdapter(
    private val filters: List<Filter>,
    private val onFilterSelected: (Filter) -> Unit
) : RecyclerView.Adapter<FiltersAdapter.FilterViewHolder>() {

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): FilterViewHolder {
        val view = LayoutInflater.from(parent.context).inflate(R.layout.filter_item, parent, false)
        return FilterViewHolder(view)
    }

    override fun onBindViewHolder(holder: FilterViewHolder, position: Int) {
        val filter = filters[position]
        Log.d("FilterBinding", "Binding filter: ${filter.name}")
        holder.bind(filter, onFilterSelected)
    }

    override fun getItemCount(): Int = filters.size

    class FilterViewHolder(itemView: View) : RecyclerView.ViewHolder(itemView) {
        private val filterName: TextView = itemView.findViewById(R.id.filterName)

        fun bind(filter: Filter, onFilterSelected: (Filter) -> Unit) {
            filterName.text = filter.name
            itemView.setOnClickListener { onFilterSelected(filter) }
        }
    }
}
