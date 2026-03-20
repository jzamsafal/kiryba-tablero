<!---
	funciones_mt940.cfm
	Funciones auxiliares para lectura de archivos MT940.
	Incluir con <cfinclude> antes de usarlas.
--->

<cffunction name="extraerCuentasMT940" returntype="string" output="false"
	hint="Lee un archivo MT940 desde las rutas locales conocidas y devuelve las cuentas únicas encontradas en etiquetas :25: separadas por <br>. Devuelve cadena vacía si no encuentra el archivo o no hay etiquetas :25:.">

	<cfargument name="filename" type="string" required="true">

	<cfset var filePath  = "">
	<cfset var fileContent = "">
	<cfset var lineas    = []>
	<cfset var cuentas   = []>
	<cfset var linea     = "">
	<cfset var cuenta    = "">

	<!--- Rutas locales donde puede encontrarse el archivo --->
	<cfset var rutas = [
		"C:/Interfaces/KIRYBA/Recibido_kiryba/#arguments.filename#",
		"C:/Interfaces/KIRYBA/Procesado/Recibido/#arguments.filename#"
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

		<!--- Dividir por lineas (soporta \r\n y \n) --->
		<cfset lineas = listToArray(fileContent, chr(10))>

		<cfloop array="#lineas#" index="linea">
			<cfset linea = trim(linea)>  <!--- trim elimina \r residual --->
			<cfif left(linea, 4) eq ":25:">
				<cfset cuenta = trim(mid(linea, 5, len(linea)))>
				<cfif len(cuenta) AND NOT arrayFind(cuentas, cuenta)>
					<cfset arrayAppend(cuentas, cuenta)>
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
