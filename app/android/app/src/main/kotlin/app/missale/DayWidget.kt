package app.missale

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Bundle
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.text.TextUtils
import android.text.format.DateFormat
import android.widget.RemoteViews
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * The home-screen widget: the top of the day's Mass, as the app draws it
 * (`DayMasthead`). It runs without Flutter, so the app gives it the Masses of
 * the days ahead and its font and colours (channel "missale/widget",
 * `lib/data/day_widget.dart`), and it shows each on its day, redrawn just
 * after midnight. A widget cannot use an app's fonts in its text views, so
 * it is drawn as one picture. Beyond the days it has (or before the app was
 * first opened) it shows the date alone.
 */
class DayWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { manager.updateAppWidget(it, views(context, manager, it)) }
        // RTC, not RTC_WAKEUP: if the screen is off, it can wait until it is on.
        val midnight = Calendar.getInstance().apply {
            add(Calendar.DAY_OF_YEAR, 1)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 5)
        }
        alarms(context).set(AlarmManager.RTC, midnight.timeInMillis, redraw(context, ids))
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        manager.updateAppWidget(id, views(context, manager, id))
    }

    override fun onDisabled(context: Context) {
        alarms(context).cancel(redraw(context, IntArray(0)))
    }

    /** What the widget shows of a day. */
    private class Day(
        val date: String,
        val title: String,
        val translated: String,
        val rank: String,
        val color: Int?,
    )

    /** How much of the masthead is drawn, and at what size. */
    private class Fit(val cross: Boolean, val translated: Boolean, val scale: Float)

    /** A block of text and the space after it; [icon]: the size of the chasuble before it, if any. */
    private class Piece(val layout: StaticLayout, val after: Float, val icon: Float = 0f)

    companion object {
        private const val PREFS = "missale_widget"

        /** Where Flutter's assets are in the APK. */
        private const val ASSETS = "flutter_assets/"
        private const val CROSS_FONT = "assets/fonts/Junicode-Regular.ttf"

        /** The chasuble's size at a scale of 1, in dp. */
        private const val CHASUBLE_WIDTH = 14f
        private const val CHASUBLE_HEIGHT = 18f
        private val ROSE = Color.rgb(0xE8, 0x91, 0xB0)

        /** From the whole masthead down to what a small widget has room for. */
        private val FITS = listOf(
            Fit(true, true, 1f),
            Fit(true, true, .9f),
            Fit(false, true, 1f),
            Fit(false, true, .9f),
            Fit(false, true, .8f),
            Fit(false, false, .85f),
            Fit(false, false, .7f),
            Fit(false, false, .6f),
        )

        private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        private fun alarms(context: Context) = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        private fun redraw(context: Context, ids: IntArray) = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, DayWidget::class.java)
                .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        /** The last day the widget has, as `yyyy-MM-dd`, if written for [key] (the language shown). */
        fun until(context: Context, key: String): String? {
            val prefs = prefs(context)
            return if (prefs.getString("key", null) == key) prefs.getString("until", null) else null
        }

        fun setLook(context: Context, look: String) {
            prefs(context).edit().putString("look", look).apply()
            redrawAll(context)
        }

        fun setDays(context: Context, days: String, until: String, key: String) {
            prefs(context).edit().putString("days", days).putString("until", until).putString("key", key).apply()
            redrawAll(context)
        }

        private fun redrawAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, DayWidget::class.java))
            if (ids.isNotEmpty()) redraw(context, ids).send()
        }

        private fun today(context: Context): Day {
            val now = Date()
            val key = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(now)
            val day = JSONObject(prefs(context).getString("days", null) ?: "{}").optJSONObject(key)
            if (day != null) {
                return Day(
                    day.optString("date"),
                    day.optString("title"),
                    day.optString("translated"),
                    day.optString("rank"),
                    color(day.optString("color")),
                )
            }
            val locale = Locale.getDefault()
            val date = SimpleDateFormat(DateFormat.getBestDateTimePattern(locale, "EEEEdMMMM"), locale).format(now)
            return Day(date.replaceFirstChar { it.titlecase(locale) }, "Missale Romanum", "", "", null)
        }

        private fun views(context: Context, manager: AppWidgetManager, id: Int): RemoteViews {
            val day = today(context)
            return RemoteViews(context.packageName, R.layout.widget_day).apply {
                val (width, height) = size(context, manager.getAppWidgetOptions(id))
                setImageViewBitmap(R.id.widget_image, picture(context, day, width, height))
                setContentDescription(
                    R.id.widget_image,
                    listOf(day.date, day.title, day.translated, day.rank).filter { it.isNotEmpty() }.joinToString(". "),
                )
                setOnClickPendingIntent(
                    R.id.widget_root,
                    PendingIntent.getActivity(
                        context,
                        0,
                        Intent(context, MainActivity::class.java),
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
            }
        }

        /** The widget's size in pixels: launchers report it as a range, narrowest when upright. */
        private fun size(context: Context, options: Bundle): Pair<Int, Int> {
            val upright = context.resources.configuration.orientation != Configuration.ORIENTATION_LANDSCAPE
            val width = options.getInt(
                if (upright) AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH else AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH,
            )
            val height = options.getInt(
                if (upright) AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT else AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT,
            )
            val density = context.resources.displayMetrics.density
            return Pair(
                ((if (width > 0) width else 320) * density).toInt(),
                ((if (height > 0) height else 170) * density).toInt(),
            )
        }

        private fun font(context: Context, path: String): Typeface? =
            if (path.isEmpty()) null else try {
                Typeface.createFromAsset(context.assets, ASSETS + path)
            } catch (e: RuntimeException) {
                null
            }

        /** The masthead, as `DayMasthead` lays it out, in the largest [Fit] with room. */
        private fun picture(context: Context, day: Day, width: Int, height: Int): Bitmap {
            val look = JSONObject(prefs(context).getString("look", null) ?: "{}")
            fun colour(name: String, fallback: Int) =
                if (look.has(name)) look.optLong(name).toInt() else context.getColor(fallback)
            val page = colour("page", R.color.widget_page)
            val ink = colour("ink", R.color.widget_ink)
            val rubric = colour("rubric", R.color.widget_rubric)
            val muted = colour("muted", R.color.widget_muted)
            val regular = font(context, look.optString("font")) ?: Typeface.SERIF
            val italic = font(context, look.optString("italic"))
            val cross = font(context, CROSS_FONT) ?: regular
            val density = context.resources.displayMetrics.density
            val margin = 12 * density
            val inner = (width - 2 * margin).toInt().coerceAtLeast(1)
            val iconGap = 8 * density
            val vestment = !look.optBoolean("monochrome")

            fun paint(typeface: Typeface, size: Float, color: Int, slanted: Boolean = false) =
                TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    this.typeface = typeface
                    textSize = size * density
                    this.color = color
                    if (slanted && italic == null) textSkewX = -0.25f
                }

            fun block(text: String, paint: TextPaint, wide: Int, lines: Int, align: Layout.Alignment) =
                StaticLayout.Builder.obtain(text, 0, text.length, paint, wide)
                    .setAlignment(align)
                    .setMaxLines(lines)
                    .setEllipsize(TextUtils.TruncateAt.END)
                    .build()

            fun pieces(fit: Fit): List<Piece> {
                val s = fit.scale
                val center = Layout.Alignment.ALIGN_CENTER
                return buildList {
                    add(Piece(block(day.date, paint(regular, 14 * s, ink), inner, 1, center), 4 * density * s))
                    if (fit.cross) {
                        add(Piece(block("✠", paint(cross, 24 * s, rubric), inner, 1, center), 4 * density * s))
                    }
                    val title = paint(regular, 24 * s, ink).apply { letterSpacing = 1f / 24f }
                    val lastGap = if (day.rank.isNotEmpty() && !(fit.translated && day.translated.isNotEmpty())) 6 * density * s else 0f
                    add(Piece(block(day.title, title, inner, 3, center), lastGap))
                    if (fit.translated && day.translated.isNotEmpty()) {
                        val other = paint(italic ?: regular, 16 * s, muted, slanted = true)
                        add(Piece(block(day.translated, other, inner, 2, center), 6 * density * s))
                    }
                    if (day.rank.isNotEmpty()) {
                        val rank = paint(italic ?: regular, 14 * s, rubric, slanted = true)
                        if (vestment) {
                            val icon = density * s
                            val wide = (inner - CHASUBLE_WIDTH * icon - iconGap).toInt().coerceAtLeast(1)
                            add(Piece(block(day.rank, rank, wide, 1, Layout.Alignment.ALIGN_NORMAL), 0f, icon))
                        } else {
                            add(Piece(block(day.rank, rank, inner, 1, center), 0f))
                        }
                    }
                }
            }

            fun tall(all: List<Piece>) = all.sumOf { (it.layout.height + it.after).toDouble() }.toFloat()
            val room = height - 2 * 8 * density
            val chosen = FITS.asSequence().map(::pieces).firstOrNull { tall(it) <= room } ?: pieces(FITS.last())

            val out = Bitmap.createBitmap(width.coerceAtLeast(1), height.coerceAtLeast(1), Bitmap.Config.ARGB_8888)
            val canvas = Canvas(out)
            val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = page }
            val corner = 16 * density
            canvas.drawRoundRect(RectF(0f, 0f, width.toFloat(), height.toFloat()), corner, corner, fill)
            var y = (height - tall(chosen)) / 2
            for (piece in chosen) {
                var x = margin
                if (piece.icon > 0f) {
                    val wide = CHASUBLE_WIDTH * piece.icon
                    x = (width - wide - iconGap - piece.layout.getLineWidth(0)) / 2
                    canvas.save()
                    canvas.translate(x, y + (piece.layout.height - CHASUBLE_HEIGHT * piece.icon) / 2)
                    canvas.scale(piece.icon, piece.icon)
                    chasuble(canvas, day.color ?: Color.TRANSPARENT)
                    canvas.restore()
                    x += wide + iconGap
                }
                canvas.save()
                canvas.translate(x, y)
                piece.layout.draw(canvas)
                canvas.restore()
                y += piece.layout.height + piece.after
            }
            return out
        }

        /** A fiddleback chasuble with its cross in gold, as `VestmentIcon` draws it. */
        private fun chasuble(canvas: Canvas, fill: Int) {
            val outline = Path().apply {
                moveTo(4.5f, .5f)
                quadTo(7f, 3f, 9.5f, .5f)
                lineTo(12f, 1.5f)
                cubicTo(12.5f, 4f, 10f, 5f, 10f, 7.5f)
                cubicTo(10f, 9.5f, 13f, 10.5f, 13f, 14f)
                quadTo(13f, 17.5f, 7f, 17.5f)
                quadTo(1f, 17.5f, 1f, 14f)
                cubicTo(1f, 10.5f, 4f, 9.5f, 4f, 7.5f)
                cubicTo(4f, 5f, 1.5f, 4f, 2f, 1.5f)
                close()
            }
            val cross = Path().apply {
                moveTo(7f, 6f)
                lineTo(7f, 16f)
                moveTo(4.5f, 10f)
                lineTo(9.5f, 10f)
            }
            val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = fill }
            canvas.drawPath(outline, paint)
            paint.style = Paint.Style.STROKE
            paint.strokeWidth = 1f
            paint.color = if (fill == Color.WHITE || fill == ROSE) Color.rgb(0x8A, 0x6A, 0x12) else Color.rgb(0xE0, 0xB0, 0x30)
            canvas.drawPath(outline, paint)
            paint.strokeWidth = 1.5f
            canvas.drawPath(cross, paint)
        }

        /** The day's liturgical colour, as `VestmentIcon` draws it. */
        private fun color(name: String?): Int? = when (name) {
            "white" -> Color.WHITE
            "red" -> Color.rgb(0xB3, 0x26, 0x1E)
            "green" -> Color.rgb(0x2E, 0x7D, 0x32)
            "violet" -> Color.rgb(0x6A, 0x1B, 0x9A)
            "rose" -> ROSE
            "black" -> Color.BLACK
            else -> null
        }
    }
}
