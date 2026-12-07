package com.example.fitpassapp

import android.content.Context
import androidx.credentials.CredentialManager
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import com.google.android.libraries.identity.googleid.GetGoogleIdOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential

/**
 * Configuración del inicio de sesión con Google.
 *
 * WEB_CLIENT_ID debe ser el ID de un cliente OAuth de tipo "Aplicación web"
 * creado en Google Cloud Console. Ese mismo valor se configura en el backend
 * (variable de entorno GOOGLE_CLIENT_ID en Railway), porque el servidor valida
 * que el token venga emitido para ese cliente.
 */
object GoogleAuthConfig {
    const val WEB_CLIENT_ID = "412516648834-7501jetu2tomr301g3qv4dg0mc377t3n.apps.googleusercontent.com"

    fun estaConfigurado(): Boolean {
        val id = WEB_CLIENT_ID.trim()
        return id.isNotEmpty() &&
            !id.startsWith("PEGA_AQUI") &&
            id.endsWith(".apps.googleusercontent.com")
    }
}

/**
 * Obtiene un ID token real de Google usando Credential Manager.
 * El idToken resultante es el que se envía a POST /api/auth/google.
 */
object GoogleAuthHelper {

    suspend fun obtenerIdToken(context: Context): String {
        val credentialManager = CredentialManager.create(context)

        val googleIdOption = GetGoogleIdOption.Builder()
            .setFilterByAuthorizedAccounts(false)
            .setServerClientId(GoogleAuthConfig.WEB_CLIENT_ID.trim())
            .setAutoSelectEnabled(false)
            .build()

        val request = GetCredentialRequest.Builder()
            .addCredentialOption(googleIdOption)
            .build()

        val resultado = credentialManager.getCredential(
            context = context,
            request = request
        )

        val credencial = resultado.credential
        if (credencial is CustomCredential &&
            credencial.type == GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL
        ) {
            return GoogleIdTokenCredential.createFrom(credencial.data).idToken
        }

        throw IllegalStateException("La credencial recibida no es un token de Google")
    }
}
