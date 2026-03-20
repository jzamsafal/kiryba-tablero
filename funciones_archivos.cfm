<!---
	funciones_archivos.cfm
	Funciones auxiliares para lectura de archivos de pagos/transferencias.
	Incluir con <cfinclude> antes de usarlas.
--->

<cffunction name="extraerCuentaTransfer" returntype="string" output="false"
	hint="Lee un archivo TRANSFER desde las rutas locales y devuelve valores únicos de las primeras 3 columnas (separadas por |). Solo aplica a archivos cuyo nombre contenga 'TRANSFER'. Devuelve cadena vacía si no aplica o no encuentra el archivo.">

	<cfargument name="filename" type="string" required="true">

	<cfset var filePath    = "">
	<cfset var fileContent = "">
	<cfset var lineas      = []>
	<cfset var cuentas     = []>
	<cfset var linea       = "">
	<cfset var partes      = []>
	<cfset var cuenta      = "">

	<!--- Solo procesar archivos TRANSFER --->
	<cfif NOT findNoCase("TRANSFER", arguments.filename)>
		<cfreturn "">
	</cfif>

	<!--- Rutas locales donde puede encontrarse el archivo --->
	<cfset var rutas = [
		"C:/Interfaces/KIRYBA/Enviar/#arguments.filename#",
		"C:/Interfaces/KIRYBA/Procesado/Enviado/#arguments.filename#"
	]>

	<cfloop array="#rutas#" index="local_ruta">
		<cfif fileExists(local_ruta)>
			<cfset filePath = local_ruta>
			<cfbreak>
		</cfif>
	</cfloop>

	<cfif NOT len(trim(filePath))>
		<cfreturn "">
	</cfif>

	<cftry>
		<cffile action="read" file="#filePath#" variable="fileContent" charset="utf-8">

		<!--- Dividir por líneas (soporta \r\n y \n) --->
		<cfset lineas = listToArray(fileContent, chr(10))>

		<cfloop array="#lineas#" index="linea">
			<cfset linea = trim(linea)>
			<cfif len(linea)>
				<!--- Dividir por | incluyendo campos vacíos --->
				<cfset partes = listToArray(linea, "|", true)>
				<cfif arrayLen(partes) gte 3>
					<!--- Columnas 1|2|3 — la segunda puede ser vacía (ej: SPEI||130-2424584) --->
					<cfset cuenta = partes[1] & "|" & partes[2] & "|" & partes[3]>
					<cfif len(trim(partes[1])) AND NOT arrayFind(cuentas, cuenta)>
						<cfset arrayAppend(cuentas, cuenta)>
					</cfif>
				</cfif>
			</cfif>
		</cfloop>

		<cfcatch>
			<cfreturn "">
		</cfcatch>
	</cftry>

	<cfif arrayLen(cuentas) eq 0>
		<cfreturn "">
	</cfif>

	<cfreturn arrayToList(cuentas, "<br>")>
</cffunction>
