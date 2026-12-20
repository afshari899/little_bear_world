package ir.littlebearworld

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private val Sky = Color(0xFFE6F6FF)
private val Blue = Color(0xFF3986D8)
private val Brown = Color(0xFF79503A)
private val Cream = Color(0xFFFFF8E8)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { LittleBearApp() }
    }
}

private data class GameCard(val title: String, val emoji: String, val color: Color)

@Composable
private fun LittleBearApp() {
    var page by remember { mutableStateOf("خانه") }
    var stars by remember { mutableIntStateOf(0) }
    var message by remember { mutableStateOf("سلام دوست کوچولو! بیا با هم بازی کنیم.") }
    val cards = listOf(
        GameCard("الفبا", "🔤", Color(0xFFFFE0A8)),
        GameCard("عددها", "🔢", Color(0xFFD8F0FF)),
        GameCard("حیوانات", "🐘", Color(0xFFDDF2D2)),
        GameCard("نقاشی", "🎨", Color(0xFFFFDCE8)),
        GameCard("بازی حافظه", "🧩", Color(0xFFE8DEFF))
    )
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Surface(Modifier.fillMaxSize(), color = Sky) {
            Column(Modifier.fillMaxSize().padding(18.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("⭐ $stars", fontSize = 20.sp, fontWeight = FontWeight.Bold)
                    Text("دنیای خرس کوچولو", fontSize = 23.sp, fontWeight = FontWeight.ExtraBold, color = Brown)
                }
                Spacer(Modifier.height(18.dp))
                BearGuide(message)
                Spacer(Modifier.height(18.dp))
                if (page == "خانه") {
                    Text("یکی رو انتخاب کن!", fontSize = 23.sp, fontWeight = FontWeight.Bold, color = Brown)
                    Spacer(Modifier.height(12.dp))
                    LazyVerticalGrid(
                        columns = GridCells.Fixed(2), modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(12.dp),
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        items(cards) { card ->
                            Card(
                                modifier = Modifier.fillMaxWidth().height(132.dp).clickable {
                                    page = card.title
                                    message = when (card.title) {
                                        "الفبا" -> "آفرین! بیا حروف رو یاد بگیریم."
                                        "عددها" -> "بیا با هم بشماریم!"
                                        "حیوانات" -> "بیا حیوانات رو بشناسیم."
                                        "نقاشی" -> "چه نقاش قشنگی هستی!"
                                        else -> "بیا جفت‌های شبیه هم رو پیدا کنیم."
                                    }
                                },
                                shape = RoundedCornerShape(24.dp),
                                colors = CardDefaults.cardColors(containerColor = card.color)
                            ) {
                                Column(Modifier.fillMaxSize().padding(10.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
                                    Text(card.emoji, fontSize = 42.sp)
                                    Text(card.title, fontSize = 19.sp, fontWeight = FontWeight.Bold, color = Brown)
                                }
                            }
                        }
                    }
                } else {
                    Button(onClick = { page = "خانه"; message = "خوش برگشتی! کدوم بازی رو دوست داری؟" }) {
                        Text("برگشت به خانه", fontSize = 18.sp)
                    }
                    Spacer(Modifier.height(12.dp))
                    when (page) {
                        "الفبا" -> LearningLetters { stars++; message = "آفرین! یک ستاره گرفتی." }
                        "عددها" -> LearningNumbers { stars++; message = "عالی شمردی! یک ستاره گرفتی." }
                        "حیوانات" -> AnimalGame { stars++; message = "درست گفتی! یک ستاره گرفتی." }
                        "نقاشی" -> SimpleColorPage()
                        else -> MemoryIntro()
                    }
                }
            }
        }
    }
}

@Composable
private fun BearGuide(message: String) {
    Card(colors = CardDefaults.cardColors(containerColor = Cream), shape = RoundedCornerShape(24.dp)) {
        Row(Modifier.fillMaxWidth().padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
            Text("🐻\n👕", fontSize = 42.sp, textAlign = TextAlign.Center)
            Spacer(Modifier.width(12.dp))
            Text(message, fontSize = 18.sp, fontWeight = FontWeight.Medium, color = Brown)
        }
    }
}

@Composable
private fun LearningLetters(onNext: () -> Unit) {
    var index by remember { mutableIntStateOf(0) }
    val letters = listOf("آ" to "آ مثل آلبالو 🍒", "ب" to "ب مثل بادکنک 🎈", "پ" to "پ مثل پروانه 🦋", "ت" to "ت مثل توپ ⚽", "م" to "م مثل موز 🍌")
    val item = letters[index % letters.size]
    Text(item.first, fontSize = 100.sp, fontWeight = FontWeight.ExtraBold, color = Blue)
    Text(item.second, fontSize = 25.sp, textAlign = TextAlign.Center)
    Spacer(Modifier.height(16.dp))
    Button(onClick = { index++; onNext() }) { Text("بعدی", fontSize = 22.sp) }
}

@Composable
private fun LearningNumbers(onNext: () -> Unit) {
    var count by remember { mutableIntStateOf(1) }
    Text("$count", fontSize = 90.sp, fontWeight = FontWeight.Bold, color = Blue)
    Text((1..count.coerceAtMost(5)).joinToString("  ") { "🍎" }, fontSize = 34.sp)
    Spacer(Modifier.height(16.dp))
    Button(onClick = { count = if (count == 5) 1 else count + 1; onNext() }) { Text("بشماریم!", fontSize = 22.sp) }
}

@Composable
private fun AnimalGame(onCorrect: () -> Unit) {
    var chosen by remember { mutableStateOf("") }
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text("کدوم حیوان خرطوم داره؟", fontSize = 23.sp, textAlign = TextAlign.Center)
        Spacer(Modifier.height(18.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(18.dp)) {
            listOf("🐘" to "فیل", "🐱" to "گربه", "🐰" to "خرگوش").forEach { (emoji, name) ->
                Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.clickable { chosen = name }) {
                    Text(emoji, fontSize = 48.sp)
                    Text(name, fontSize = 18.sp)
                }
            }
        }
        Spacer(Modifier.height(16.dp))
        if (chosen.isNotEmpty()) {
            Text(if (chosen == "فیل") "آفرین! 🥳" else "اشکالی نداره، دوباره تلاش کن!", fontSize = 21.sp)
            if (chosen == "فیل") Button(onClick = onCorrect) { Text("گرفتن ستاره ⭐") }
        }
    }
}

@Composable
private fun SimpleColorPage() {
    Text("رنگ مورد علاقه‌ات رو انتخاب کن", fontSize = 21.sp)
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp), modifier = Modifier.padding(16.dp)) {
        listOf(Color.Red, Color.Blue, Color.Yellow, Color.Green, Color.Magenta).forEach { color ->
            Box(Modifier.size(44.dp).background(color, RoundedCornerShape(50)))
        }
    }
    Text("بخش نقاشی آزاد در مرحلهٔ بعد کامل می‌شود.", fontSize = 16.sp, textAlign = TextAlign.Center)
}

@Composable
private fun MemoryIntro() {
    Text("بازی پیدا کردن جفت تصویرها", fontSize = 22.sp, textAlign = TextAlign.Center)
    Text("🧸     🐻     🧸     🐻", fontSize = 40.sp)
    Text("بازی حافظهٔ کامل در مرحلهٔ بعد اضافه می‌شود.", fontSize = 16.sp, textAlign = TextAlign.Center)
}
