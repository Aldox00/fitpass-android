[1mdiff --git a/app/src/main/java/com/example/fitpassapp/AdminScreen.kt b/app/src/main/java/com/example/fitpassapp/AdminScreen.kt[m
[1mindex 565722d..505027f 100644[m
[1m--- a/app/src/main/java/com/example/fitpassapp/AdminScreen.kt[m
[1m+++ b/app/src/main/java/com/example/fitpassapp/AdminScreen.kt[m
[36m@@ -25,6 +25,7 @@[m [mimport androidx.compose.ui.unit.dp[m
 import androidx.compose.ui.unit.sp[m
 import com.google.gson.Gson[m
 import com.google.gson.reflect.TypeToken[m
[32m+[m[32mimport java.util.Locale[m
 import kotlinx.coroutines.launch[m
 [m
 private val naranjaFitPass = Color(0xFFFF5722)[m
[36m@@ -103,6 +104,30 @@[m [mprivate fun filtrarPrecioDecimal(texto: String): String {[m
     return limpio.substring(0, idx + 1) + limpio.substring(idx + 1).replace(".", "").take(2)[m
 }[m
 [m
[32m+[m[32mprivate fun filtrarCoordenadaDecimal(texto: String): String {[m
[32m+[m[32m    val limpio = texto.filter { it.isDigit() || it == '.' || it == '-' }[m
[32m+[m[32m    val sinSignoExtra = if (limpio.startsWith("-")) {[m
[32m+[m[32m        "-" + limpio.drop(1).replace("-", "")[m
[32m+[m[32m    } else {[m
[32m+[m[32m        limpio.replace("-", "")[m
[32m+[m[32m    }[m
[32m+[m[32m    val idx = sinSignoExtra.indexOf('.')[m
[32m+[m[32m    if (idx == -1) return sinSignoExtra[m
[32m+[m[32m    return sinSignoExtra.substring(0, idx + 1) + sinSignoExtra.substring(idx + 1).replace(".", "")[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32mprivate fun filtrarNombreGimnasio(texto: String): String = texto.filter { ch ->[m
[32m+[m[32m    ch.isLetterOrDigit() || ch == ' ' || ch == '.' || ch == '-'[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32mprivate fun filtrarDireccionGimnasio(texto: String): String = texto.filter { ch ->[m
[32m+[m[32m    ch.isLetterOrDigit() || ch == ' ' || ch == '#' || ch == '.' || ch == ',' || ch == '-'[m
[32m+[m[32m}[m
[32m+[m
[32m+[m[32mprivate fun filtrarCiudadGimnasio(texto: String): String = texto.filter { ch ->[m
[32m+[m[32m    ch.isLetter() || ch == ' '[m
[32m+[m[32m}[m
[32m+[m
 private fun esCorreoValido(correo: String): Boolean {[m
     val limpio = correo.trim()[m
     if (limpio.isEmpty() || !Patterns.EMAIL_ADDRESS.matcher(limpio).matches()) return false[m
[36m@@ -127,6 +152,19 @@[m [mfun AdminScreen([m
     var cobrandoSocioId by remember { mutableStateOf<Long?>(null) }[m
     var filtroIdSocioApartado by remember { mutableStateOf("") }[m
 [m
[32m+[m[32m    var gimnasioReporteIdInput by remember { mutableStateOf("1") }[m
[32m+[m[32m    var reporteHoy by remember { mutableStateOf<ReporteDiarioGimnasioDto?>(null) }[m
[32m+[m[32m    var cargandoReporte by remember { mutableStateOf(false) }[m
[32m+[m
[32m+[m[32m    var nombreGimnasioInput by remember { mutableStateOf("") }[m
[32m+[m[32m    var direccionGimnasioInput by remember { mutableStateOf("") }[m
[32m+[m[32m    var ciudadGimnasioInput by remember { mutableStateOf("Suchiapa") }[m
[32m+[m[32m    var latitudGimnasioInput by remember { mutableStateOf("16.6215427") }[m
[32m+[m[32m    var longitudGimnasioInput by remember { mutableStateOf("-93.1047773") }[m
[32m+[m[32m    var errorGimnasio by remember { mutableStateOf<String?>(null) }[m
[32m+[m[32m    var buscandoUbicacionGym by remember { mutableStateOf(false) }[m
[32m+[m[32m    var creandoGimnasio by remember { mutableStateOf(false) }[m
[32m+[m
     var nombreProductoInput by remember { mutableStateOf("") }[m
     var errorNombreProducto by remember { mutableStateOf<String?>(null) }[m
     var precioProductoInput by remember { mutableStateOf("") }[m
[36m@@ -155,6 +193,124 @@[m [mfun AdminScreen([m
     var errorCorreoAdmin by remember { mutableStateOf<String?>(null) }[m
     var asignandoAdmin by remember { mutableStateOf(false) }[m
 [m
[32m+[m[32m    fun cargarReporteHoy() {[m
[32m+[m[32m        val gymId = gimnasioReporteIdInput.trim().toLongOrNull() ?: 1L[m
[32m+[m[32m        scope.launch {[m
[32m+[m[32m            cargandoReporte = true[m
[32m+[m[32m            try {[m
[32m+[m[32m                val resp = RetrofitClient.apiService.obtenerReporteDiarioGimnasio(gymId)[m
[32m+[m[32m                reporteHoy = if (resp.isSuccessful && resp.body()?.exito == true) {[m
[32m+[m[32m                    resp.body()?.datos[m
[32m+[m[32m                } else {[m
[32m+[m[32m                    null[m
[32m+[m[32m                }[m
[32m+[m[32m            } catch (_: Exception) {[m
[32m+[m[32m                reporteHoy = null[m
[32m+[m[32m            } finally {[m
[32m+[m[32m                cargandoReporte = false[m
[32m+[m[32m            }[m
[32m+[m[32m        }[m
[32m+[m[32m    }[m
[32m+[m
[32m+[m[32m    fun buscarCoordenadasGimnasio() {[m
[32m+[m[32m        val dir = direccionGimnasioInput.trim().replace(Regex("\\s+"), " ")[m
[32m+[m[32m        val ciu = ciudadGimnasioInput.trim().replace(Regex("\\s+"), " ").ifBlank { "Suchiapa" }[m
[32m+[m[32m        val consulta = listOf(dir, ciu, "Chiapas, Mexico").filter { it.isNotBlank() }.joinToString(", ")[m
[32m+[m
[32m+[m[32m        if (dir.count { it.isLetter() } < 2 && ciu.count { it.isLetter() } < 3) {[m
[32m+[m[32m            errorGimnasio = "Escribe una dirección o ciudad válida para ubicar"[m
[32m+[m[32m            return[m
[32m+[m[32m        }[m
[32m+[m
[32m+[m[32m        errorGimnasio = null[m
[32m+[m[32m        focusManager.clearFocus()[m
[32m+[m[32m        scope.launch {[m
[32m+[m[32m            buscandoUbicacionGym = true[m
[32m+[m[32m            try {[m
[32m+[m[32m                val resp = RetrofitClient.apiService.buscarUbicacion(consulta)[m
[32m+[m[32m                val mejor = resp.body()?.firstOrNull()[m
[32m+[m[32m                val latApi = mejor?.lat?.toDoubleOrNull()[m
[32m+[m[32m                val lonApi = mejor?.lon?.toDoubleOrNull()[m
[32m+[m
[32m+[m[32m                if (resp.isSuccessful && latApi != null && lonApi != null) {[m
[32m+[m[32m                    latitudGimnasioInput = String.format(Locale.US, "%.7f", latApi)[m
[32m+[m[32m                    longitudGimnasioInput = String.format(Locale.US, "%.7f", lonApi)[m
[32m+[m[32m                    Toast.makeText([m
[32m+[m[32m                        context,[m
[32m+[m[32m                        "Ubicación encontrada: ${mejor.display_name?.take(45) ?: ciu}",[m
[32m+[m[32m                        Toast.LENGTH_SHORT[m
[32m+[m[32m                    ).show()[m
[32m+[m[32m                } else {[m
[32m+[m[32m                    latitudGimnasioInput = "16.6215427"[m
[32m+[m[32m                    longitudGimnasioInput = "-93.1047773"[m
[32m+[m[32m                    Toast.makeText(context, "Se usaron coordenadas base de $ciu", Toast.LENGTH_SHORT).show()[m
[32m+[m[32m                }[m
[32m+[m[32m            } catch (e: Exception) {[m
[32m+[m[32m                errorGimnasio = "No se pudo consultar ubicación: ${e.message}"[m
[32m+[m[32m            } finally {[m
[32m+[m[32m                buscandoUbicacionGym = false[m
[32m+[m[32m            }[m
[32m+[m[32m        }[m
[32m+[m[32m    }[m
[32m+[m
[32m+[m[32m    fun registrarGimnasioNuevo() {[m
[32m+[m[32m        val nombre = nombreGimnasioInput.trim().replace(Regex("\\s+"), " ")[m
[32m+[m[32m        val direccion = direccionGimnasioInput.trim().replace(Regex("\\s+"), " ")[m
[32m+[m[32m        val ciudad = ciudadGimnasioInput.trim().replace(Regex("\\s+"), " ").ifBlank { "Suchiapa" }[m
[32m+[m[32m        val lat = latitudGimnasioInput.trim().toDoubleOrNull()[m
[32m+[m[32m        val lon = longitudGimnasioInput.trim().toDoubleOrNull()[m
[32m+[m
[32m+[m[32m        if (nombre.count { it.isLetter() } < 3) {[m
[32m+[m[32m            errorGimnasio = "El nombre debe tener al menos 3 letras"[m
[32m+[m[32m            return[m
[32m+[m[32m        }[m
[32m+[m[32m        if (direccion.count { it.isLetter() } < 3) {[m
[32m+[m[32m            errorGimnasio = "Ingresa una dirección válida (ej. Av. Central #120)"[m
[32m+[m[32m            return[m
[32m+[m[32m        }[m
[32m+[m[32m        if (ciudad.count { it.isLetter() } < 3) {[m
[32m+[m[32m            errorGimnasio = "Ingresa una ciudad válida"[m
[32m+[m[32m            return[m
[32m+[m[32m        }[m
[32m+[m[32m        if (lat == null || lat !in -90.0..90.0 || lon == null || lon !in -180.0..180.0) {[m
[32m+[m[32m            errorGimnasio = "Coordenadas inválidas; presiona 'Auto-ubicar'"[m
[32m+[m[32m            return[m
[32m+[m[32m        }[m
[32m+[m
[32m+[m[32m        errorGimnasio = null[m
[32m+[m[32m        focusManager.clearFocus()[m
[32m+[m[32m        scope.launch {[m
[32m+[m[32m            creandoGimnasio = true[m
[32m+[m[32m            try {[m
[32m+[m[32m                val resp = RetrofitClient.apiService.crearGimnasio([m
[32m+[m[32m                    GimnasioRequestDto([m
[32m+[m[32m                        nombre = nombre,[m
[32m+[m[32m                        direccion = direccion,[m
[32m+[m[32m                        ciudad = ciudad,[m
[32m+[m[32m                        latitud = lat,[m
[32m+[m[32m                        longitud = lon[m
[32m+[m[32m                    )[m
[32m+[m[32m                )[m
[32m+[m[32m                if (resp.isSuccessful && resp.body()?.exito == true) {[m
[32m+[m[32m                    Toast.makeText([m
[32m+[m[32m                        context,[m
[32m+[m[32m                        resp.body()?.mensaje?.takeIf { it.isNotBlank() } ?: "Gimnasio \"$nombre\" registrado",[m
[32m+[m[32m                        Toast.LENGTH_LONG[m
[32m+[m[32m                    ).show()[m
[32m+[m[32m                    nombreGimnasioInput = ""[m
[32m+[m[32m                    direccionGimnasioInput = ""[m
[32m+[m[32m                } else {[m
[32m+[m[32m                    errorGimnasio = resp.body()?.mensaje?.takeIf { it.isNotBlank() }[m
[32m+[m[32m                        ?: "No se pudo registrar (${resp.code()})"[m
[32m+[m[32m                }[m
[32m+[m[32m            } catch (e: Exception) {[m
[32m+[m[32m                errorGimnasio = "Error de conexión: ${e.message}"[m
[32m+[m[32m            } finally {[m
[32m+[m[32m                creandoGimnasio = false[m
[32m+[m[32m            }[m
[32m+[m[32m        }[m
[32m+[m[32m    }[m
[32m+[m
     fun cargarDatosAdmin() {[m
         scope.launch {[m
             cargando = true[m
[36m@@ -181,6 +337,8 @@[m [mfun AdminScreen([m
                 apartadosActivos = if (respApartados.isSuccessful && respApartados.body()?.exito == true) {[m
                     respApartados.body()?.datos ?: emptyList()[m
                 } else emptyList()[m
[32m+[m
[32m+[m[32m                cargarReporteHoy()[m
             } catch (e: Exception) {[m
                 Log.e("AdminScreen", "Error de red: ${e.message}")[m
                 productos = emptyList()[m
[36m@@ -446,10 +604,13 @@[m [mfun AdminScreen([m
 [m
         Spacer(modifier = Modifier.height(20.dp))[m
 [m
[31m-        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {[m
[31m-            listOf("Tienda", "Membresías", "Usuarios").forEachIndexed { index, titulo ->[m
[32m+[m[32m        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {[m
[32m+[m[32m            listOf("Tienda", "Membresías", "Usuarios", "Reportes").forEachIndexed { index, titulo ->[m
                 Button([m
[31m-                    onClick = { pestanaAdmin = index },[m
[32m+[m[32m                    onClick = {[m
[32m+[m[32m                        pestanaAdmin = index[m
[32m+[m[32m                        if (index == 3) cargarReporteHoy()[m
[32m+[m[32m                    },[m
                     modifier = Modifier.weight(1f).height(36.dp),[m
                     colors = ButtonDefaults.buttonColors([m
                         containerColor = if (pestanaAdmin == index) naranjaFitPass else fondoCard,[m
[36m@@ -457,7 +618,7 @@[m [mfun AdminScreen([m
                     ),[m
                     shape = RoundedCornerShape(8.dp),[m
                     contentPadding = PaddingValues(0.dp)[m
[31m-                ) { Text(titulo, fontSize = 11.sp, fontWeight = FontWeight.Bold) }[m
[32m+[m[32m                ) { Text(titulo, fontSize = 10.sp, fontWeight = FontWeight.Bold) }[m
             }[m
         }[m
 [m
[36m@@ -813,6 +974,273 @@[m [mfun AdminScreen([m
                     }[m
                 }[m
             }[m
[32m+[m
[32m+[m[32m            3 -> {[m
[32m+[m[32m                Card([m
[32m+[m[32m                    shape = RoundedCornerShape(16.dp),[m
[32m+[m[32m                    colors = CardDefaults.cardColors(containerColor = fondoCard),[m
[32m+[m[32m                    modifier = Modifier.fillMaxWidth()[m
[32m+[m[32m                ) {[m
[32m+[m[32m                    Column(modifier = Modifier.padding(16.dp)) {[m
[32m+[m[32m                        Row([m
[32m+[m[32m                            modifier = Modifier.fillMaxWidth(),[m
[32m+[m[32m                            horizontalArrangement = Arrangement.SpaceBetween,[m
[32m+[m[32m                            verticalAlignment = Alignment.CenterVertically[m
[32m+[m[32m                        ) {[m
[32m+[m[32m                            Column(modifier = Modifier.weight(1f)) {[m
[32m+[m[32m                                Text([m
[32m+[m[32m                                    text = "Reporte Diario de Pases",[m
[32m+[m[32m                                    fontSize = 15.sp,[m
[32m+[m[32m                                    fontWeight = FontWeight.Bold,[m
[32m+[m[32m                                    color = Color(0xFFFF9800)[m
[32m+[m[32m                                )[m
[32m+[m[32m                                Text([m
[32m+[m[32m                                    text = reporteHoy?.fechaReporte?.let { "Fecha: $it" } ?: "Asistencias y aforo de hoy",[m
[32m+[m[32m                                    fontSize = 11.sp,[m
[32m+[m[32m                                    color = textoSecundario[m
[32m+[m[32m                                )[m
[32m+[m[32m                            }[m
[32m+[m
[32m+[m[32m                            Row([m
[32m+[m[32m                                verticalAlignment = Alignment.CenterVertically,[m
[32m+[m[32m                                horizontalArrangement = Arrangement.spacedBy(8.dp)[m
[32m+[m[32m                            ) {[m
[32m+[m[32m                                OutlinedTextField([m
[32m+[m[32m                                    value = gimnasioReporteIdInput,[m
[32m+[m[32m                                    onValueChange = { gimnasioReporteIdInput = it.filter { c -> c.isDigit() }.take(4) },[m
[32m+[m[32m                                    label = { Text("Gym ID", fontSize = 10.sp) },[m
[32m+[m[32m                                    keyboardOptions = KeyboardOptions([m
[32m+[m[32m                                        keyboardType = KeyboardType.Number,[m
[32m+[m[32m                                        imeAction = ImeAction.Search[m
[32m+[m[32m                                    ),[m
[32m+[m[32m                                    keyboardActions = KeyboardActions(onSearch = { cargarReporteHoy() }),[m
[32m+[m[32m                                    singleLine = true,[m
[32m+[m[32m                                    modifier = Modifier.width(82.dp),[m
[32m+[m[32m                                    colors = campoOscuroColors()[m
[32m+[m[32m                                )[m
[32m+[m[32m                                Button([m
[32m+[m[32m                                    onClick = { cargarReporteHoy() },[m
[32m+[m[32m                                    enabled = !cargandoReporte,[m
[32m+[m[32m                                    colors = ButtonDefaults.buttonColors([m
[32m+[m[32m                                        containerColor = naranjaFitPass,[m
[32m+[m[32m                                        contentColor = Color.White[m
[32m+[m[32m                                    ),[m
[32m+[m[32m                                    shape = RoundedCornerShape(8.dp),[m
[32m+[m[32m                                    contentPadding = PaddingValues(horizontal = 10.dp, vertical = 4.dp),[m
[32m+[m[32m                                    modifier = Modifier.height(36.dp)[m
[32m+[m[32m                                ) {[m
[32m+[m[32m                                    Text(if (cargandoReporte) "..." else "Ver", fontSize = 11.sp, fontWeight = FontWeight.Bold)[m
[32m+[m[32m                                }[m
[32m+[m[32m                            }[m
[32m+[m[32m                        }[m
[32m+[m
[32m+[m[32m                        Spacer(modifier = Modifier.height(12.dp))[m
[32m+[m
[32m+[m[32m                        if (cargandoReporte) {[m
[32m+[m[32m                            Box([m
[32m+[m[32m                                modifier = Modifier.fillMaxWidth().padding(vertical = 12.dp),[m
[32m+[m[32m                                contentAlignment = Alignment.Center[m
[32m+[m[32m                            ) {[m
[32m+[m[32m                                CircularProgressIndicator(color = naranjaFitPass, modifier = Modifier.size(24.dp))[m
[32m+[m[32m                            }[m
[32m+[m[32m                        } else {[m
[32m+[m[32m                            val rep = reporteHoy[m
[32m+[m[32m                            Row([m
[32m+[m[32m                                modifier = Modifier.fillMaxWidth(),[m
[32m+[m[32m                                horizontalArrangement = Arrangement.spacedBy(10.dp)[m
[32m+[m[32m                            ) {[m
[32m+[m[32m                                Card([m
[32m+[m[32m                                    shape = RoundedCornerShape(12.dp),[m
[32m+[m[32m                                    colors = CardDefaults.cardColors(containerColor = fondoSubCard),[m
[32m+[m[32m                                    modifier = Modifier.weight(1f)[m
[32m+[m[32m                                ) {[m
[32m+[m[32m                                    Column(modifier = Modifier.padding(12.dp)) {[m
[32m+[m[32m                                        Text("Check-ins Hoy", fontSize = 11.sp, color = textoSecundario)[m
[32m+[m[32m                                        Text([m
[32m+[m[32m                                            text = "${rep?.totalCheckInsHoy ?: 0}",[m
[32m+[m[32m                                            fontSize = 20.sp,[m
[32m+[m[32m                                            fontWeight = FontWeight.Bold,[m
[32m+[m[32m                                            color = Color.White[m
[32m+[m[32m                                        )[m
[32m+[m[32m                                    }[m
[32m+[m[32m                                }[m
[32m+[m[32m                                Card([m
[32m+[m[32m                                    shape = RoundedCornerShape(12.dp),[m
[32m+[m[32m                                    colors = CardDefaults.cardColors(containerColor = fondoSubCard),[m
[32m+[m[32m                                    modifier = Modifier.weight(1f)[m
[32m+[m[32m                                ) {[m
[32m+[m[32m                                    Column(modifier = Modifier.padding(12.dp)) {[m
[32m+[m[32m                                        Text("Dentro Ahora", fontSize = 11.sp, color = textoSecundario)[m
[32m+[m[32m                                        Text([m
[32m+[m[32m                                            text = "${rep?.personasEntrenandoAhora ?: 0}",[m
[32m+[m[32m                                            fontSize = 20.sp,[m
[32m+[m[32m                                            fontWeight = FontWeight.Bold,[m
[32m+[m[32m                                            color = Color(0xFF81C784)[m
[32m+[m[32m                                        )[m
[32m+[m[32m                                    }[m
[32m+[m[32m                                }[m
[32m+[m[32m                            }[m
[32m+[m
[32m+[m[32m                            Spacer(modifier = Modifier.height(8.dp))[m
[32m+[m
[32m+[m[32m                            Text([m
[32m+[m[32m                                text = "Desglose: Visita ${rep?.desgloseVisita ?: 0} • Semanal ${rep?.desgloseSemanal ?: 0} • Mensual ${rep?.desgloseMensual ?: 0} • Anual ${rep?.desgloseAnual ?: 0}",[m
[32m+[m[32m                                fontSize = 11.sp,[m
[32m+[m[32m                                color = textoSecundario[m
[32m+[m[32m                            )[m
[32m+[m[32m                        }[m
[32m+[m[32m                    }[m
[32m+[m[32m                }[m
[32m+[m
[32m+[m[32m                Spacer(modifier = Modifier.height(16.dp))[m
[32m+[m
[32m+[m[32m                Card([m
[32m+[m[32m                    shape = RoundedCornerShape(16.dp),[m
[32m+[m[32m                    colors = CardDefaults.cardColors(containerColor = fondoCard),[m
[32m+[m[32m                    modifier = Modifier.fillMaxWidth()[m
[32m+[m[32m                ) {[m
[32m+[m[32m                    Column(modifier = Modifier.padding(16.dp)) {[m
[32m+[m[32m                        Text([m
[32m+[m[32m                            text = "Registrar Gimnasio",[m
[32m+[m[32m                            fontSize = 15.sp,[m
[32m+[m[32m                            fontWeight = FontWeight.Bold,[m
[32m+[m[32m                            color = Color(0xFFFF9800)[m
[32m+[m[32m                        )[m
[32m+[m[32m                        Text([m
[32m+[m[32m                            text = "Agrega una sucursal y obtén sus coordenadas automáticamente:",[m
[32m+[m[32m                            fontSize = 12.sp,[m
[32m+[m[32m                            color = textoSecundario[m
[32m+[m[32m                        )[m
[32m+[m[32m                        Spacer(modifier = Modifier.height(10.dp))[m
[32m+[m
[32m+[m[32m                        OutlinedTextField([m
[32m+[m[32m                            value = nombreGimnasioInput,[m
[32m+[m[32m                            onValueChange = {[m
[32m+[m[32m                                nombreGimnasioInput = filtrarNombreGimnasio(it).take(50)[m
[32m+[m[32m                                errorGimnasio = null[m
[32m+[m[32m                            },[m
[32m+[m[32m                            label = { Text("Nombre del gimnasio", fontSize = 12.sp) },[m
[32m+[m[32m                            placeholder = { Text("Ej. FitPass Centro", color = Color(0xFF6E6E73), fontSize = 12.sp) },[m
[32m+[m[32m                            singleLine = true,[m
[32m+[m[32m                            enabled = !creandoGimnasio && !buscandoUbicacionGym,[m
[32m+[m[32m                            modifier = Modifier.fillMaxWidth(),[m
[32m+[m[32m                            colors = campoOscuroColors()[m
[32m+[m[32m                        )[m
[32m+[m
[32m+[m[32m                        Spacer(modifier = Modifier.height(8.dp))[m
[32m+[m
[32m+[m[32m                        OutlinedTextField([m
[32m+[m[32m                            value = direccionGimnasioInput,[m
[32m+[m[32m                            onValueChange = {[m
[32m+[m[32m                                direccionGimnasioInput = filtrarDireccionGimnasio(it).take(80)[m
[32m+[m[32m                                errorGimnasio = null[m
[32m+[m[32m                            },[m
[32m+[m[32m                            label = { Text("Dirección", fontSize = 12.sp) },[m
[32m+[m[32m                            placeholder = { Text("Ej. Av. Central Norte #120", color = Color(0xFF6E6E73), fontSize = 12.sp) },[m
[32m+[m[32m                            singleLine = true,[m
[32m+[m[32m                            enabled = !creandoGimnasio && !buscandoUbicacionGym,[m
[32m+[m[32m                            modifier = Modifier.fillMaxWidth(),[m
[32m+[m[32m                            colors = campoOscuroColors()[m
[32m+[m[32m                        )[m
[32m+[m
[32m+[m[32m                        Spacer(modifier = Modifier.height(8.dp))[m
[32m+[m
[32m+[m[32m                        Row([m
[32m+[m[32m                            modifier = Modifier.fillMaxWidth(),[m
[32m+[m[32m                            horizontalArrangement = Arrangement.spacedBy(8.dp),[m
[32m+[m[32m                            verticalAlignment = Alignment.CenterVertically[m
[32m+[m[32m                        ) {[m
[32m+[m[32m                            OutlinedTextField([m
[32m+[m[32m                                value = ciudadGimnasioInput,[m
[32m+[m[32m                                onValueChange = {[m
[32m+[m[32m                                    ciudadGimnasioInput = filtrarCiudadGimnasio(it).take(40)[m
[32m+[m[32m                                    errorGimnasio = null[m
[32m+[m[32m                                },[m
[32m+[m[32m                                label = { Text("Ciudad", fontSize = 12.sp) },[m
[32m+[m[32m                                singleLine = true,[m
[32m+[m[32m                                enabled = !creandoGimnasio && !buscandoUbicacionGym,[m
[32m+[m[32m                                modifier = Modifier.weight(1f),[m
[32m+[m[32m                                colors = campoOscuroColors()[m
[32m+[m[32m                            )[m
[32m+[m
[32m+[m[32m                            Button([m
[32m+[m[32m                                onClick = { buscarCoordenadasGimnasio() },[m
[32m+[m[32m                                enabled = !creandoGimnasio && !buscandoUbicacionGym,[m
[32m+[m[32m                                colors = ButtonDefaults.buttonColors([m
[32m+[m[32m                                    containerColor = Color(0xFF333333),[m
[32m+[m[32m                                    contentColor = Color.White[m
[32m+[m[32m                                ),[m
[32m+[m[32m                                shape = RoundedCornerShape(8.dp),[m
[32m+[m[32m                                modifier = Modifier.height(48.dp)[m
[32m+[m[32m                            ) {[m
[32m+[m[32m                                Text([m
[32m+[m[32m                                    text = if (buscandoUbicacionGym) "Ubicando..." else "Auto-ubicar",[m
[32m+[m[32m                                    fontSize = 11.sp,[m
[32m+[m[32m                                    fontWeight = FontWeight.Bold[m
[32m+[m[32m                                )[m
[32m+[m[32m                            }[m
[32m+[m[32m                        }[m
[32m+[m
[32m+[m[32m                        Spacer(modifier = Modifier.height(8.dp))[m
[32m+[m
[32m+[m[32m                        Row([m
[32m+[m[32m                            modifier = Modifier.fillMaxWidth(),[m
[32m+[m[32m                            horizontalArrangement = Arrangement.spacedBy(10.dp)[m
[32m+[m[32m                        ) {[m
[32m+[m[32m                            OutlinedTextField([m
[32m+[m[32m                                value = latitudGimnasioInput,[m
[32m+[m[32m                                onValueChange = {[m
[32m+[m[32m                                    latitudGimnasioInput = filtrarCoordenadaDecimal(it).take(14)[m
[32m+[m[32m                                    errorGimnasio = null[m
[32m+[m[32m                                },[m
[32m+[m[32m                                label = { Text("Latitud", fontSize = 12.sp) },[m
[32m+[m[32m                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),[m
[32m+[m[32m                                singleLine = true,[m
[32m+[m[32m 