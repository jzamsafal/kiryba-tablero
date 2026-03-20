

<cfparam name="url.mod" default="Pagos">

<cfset modulo = lcase(trim(url.mod))>

<!-- Router / Dispatcher -->
<cfswitch expression="#modulo#">

    <cfcase value="pagos">
        <cfinclude template="tablero_pagospdf.cfm">
    </cfcase>

    <cfcase value="mt940">
        <cfinclude template="tablero_mt940.cfm">
    </cfcase>

    <cfcase value="archivos">
        <cfinclude template="tablero_archivos.cfm">
    </cfcase>

    <!-- Valor por defecto si el parámetro no coincide -->
    <cfdefaultcase>
        <h3>Módulo no encontrado</h3>
        <p>Favor de consultar un modulo valido o en su defecto consultar a Soporte Oracle.</p>
    </cfdefaultcase>

</cfswitch>
