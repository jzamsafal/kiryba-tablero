
<cfinclude template="funciones_archivos.cfm">

<cfftp action = "open"
    username = "oracle"
    connection = "ConexionSFTP50"
    password = "FJwrJB6[e##8jZ9"
    server = "10.2.19.50"
    secure = "yes" />

<cfif cfftp.succeeded>

	<cfftp action="listDir"
		name="listaDeArchivosProcesados50"
		directory="/var/tmp/Kiryba/Backup"
		timeout="90"
		connection = "ConexionSFTP50" />

	<cfftp action="listDir"
		name="listaDeArchivosPorProcesar50"
		directory="/var/tmp/Kiryba/"
		timeout="90"
		connection = "ConexionSFTP50" />


	<cfdirectory
		directory="C:/Interfaces/KIRYBA/Enviar"
		action="list"
		recurse="yes"
		type="file"
		filter="AFALTMS.*|*.txt"
		name="listaDeArchivosPorProcesar178">

	<cfdirectory
		directory="C:/Interfaces/KIRYBA/Procesado/Enviado"
		action="list"
		recurse="yes"
		type="file"
		filter="AFALTMS.*|*.txt"
		name="listaDeArchivosProcesados178">


	<cfquery name="listaDeArchivosPorProcesar50" dbtype="query">
		SELECT  name,LASTMODIFIED as fecha,type,length as size  FROM listaDeArchivosPorProcesar50
	</cfquery>


	<cfquery name="listaDeArchivosProcesados50" dbtype="query">
		SELECT name,LASTMODIFIED as fecha,type,length as size FROM listaDeArchivosProcesados50 WHERE LASTMODIFIED >= '#dateFormat(DateAdd("d", -7, now()),"yyyy-mm-dd")#'
	</cfquery>

	<cfquery name="listaDeArchivosPorProcesar178" dbtype="query">
		SELECT name,dateLastModified as fecha,type,size FROM listaDeArchivosPorProcesar178
	</cfquery>


	<cfquery name="listaDeArchivosProcesados178" dbtype="query">
		SELECT name,dateLastModified as fecha,type,size FROM listaDeArchivosProcesados178 WHERE dateLastModified >= '#dateFormat(DateAdd("d", -7, now()),"yyyy-mm-dd")#'
	</cfquery>


	<cfquery name="lista_archivos" dbtype="query">
		select name,fecha,type from listaDeArchivosProcesados50 UNION
		select name,fecha,type from listaDeArchivosPorProcesar50 UNION
		select name,fecha,type from listaDeArchivosPorProcesar178 UNION
		select name,fecha,type from listaDeArchivosProcesados178
	</cfquery>

	<cfquery name="lista_archivos2" dbtype="query">
		select name,min(fecha) as fecha from lista_archivos WHERE type = 'File' AND name like 'AFALTMS%' group by name order by fecha desc
	</cfquery>


<!DOCTYPE html>
<html lang="es">
<head>
	<meta charset="UTF-8">
	<title>Monitor Kiryba</title>
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<link rel="stylesheet" href="css/materialize.min.css">
	<link rel="stylesheet" href="https://fonts.googleapis.com/icon?family=Material+Icons">
	<style>
		body { background-color: #eceff1; font-family: 'Roboto', sans-serif; }

		nav { background-color: #1565c0; }
		nav .brand-logo { font-size: 16px; display: flex; align-items: center; gap: 8px; }
		nav ul li a { font-size: 13px; }
		nav ul li.active-tab a { border-bottom: 3px solid #fff; font-weight: 600; }

		.page-header { padding: 20px 0 8px; }
		.page-header h5 { color: #1565c0; margin: 0 0 4px; font-weight: 500; }
		.page-header p { color: #78909c; font-size: 13px; margin: 0; }

		.search-wrapper { margin: 12px 0; }
		.search-wrapper .input-field { margin: 0; }
		.search-wrapper input { border-radius: 4px; }

		.stats-row { margin: 8px 0 12px; display: flex; gap: 8px; flex-wrap: wrap; }
		.stat-chip { display: inline-flex; align-items: center; gap: 4px; padding: 5px 12px;
			border-radius: 16px; font-size: 12px; font-weight: 500; }
		.stat-chip i { font-size: 14px !important; }
		.stat-total   { background: #e3f2fd; color: #1565c0; }
		.stat-ok      { background: #e8f5e9; color: #2e7d32; }
		.stat-pending { background: #fff8e1; color: #f57f17; }
		.stat-error   { background: #ffebee; color: #c62828; }

		.card-table { background: #fff; border-radius: 4px; box-shadow: 0 1px 4px rgba(0,0,0,0.15); overflow-x: auto; width: 100%; }
		table.monitor-table { width: 100%; border-collapse: collapse; }
		table.monitor-table thead tr { background: #e3f2fd; }
		table.monitor-table th { color: #1565c0; padding: 11px 14px; font-size: 12px;
			font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; white-space: nowrap; }
		table.monitor-table td { padding: 9px 14px; border-bottom: 1px solid #f0f0f0; font-size: 13px; vertical-align: middle; }
		table.monitor-table tbody tr:last-child td { border-bottom: none; }
		table.monitor-table tbody tr:hover td { background-color: #f5f5f5; }

		.row-complete td { background-color: #f1f8e9 !important; }
		.row-complete:hover td { background-color: #dcedc8 !important; }
		.row-pending td  { background-color: #fffde7 !important; }
		.row-pending:hover td  { background-color: #fff9c4 !important; }
		.row-error td    { background-color: #fff3e0 !important; }
		.row-error:hover td    { background-color: #ffe0b2 !important; }

		.chip-ok      { background: #c8e6c9; color: #1b5e20; padding: 3px 10px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }
		.chip-pending { background: #fff9c4; color: #f57f17; padding: 3px 10px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; border: 1px solid #f9a825; }
		.chip-error   { background: #ffccbc; color: #bf360c; padding: 3px 10px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }
		.chip-success { background: #b9f6ca; color: #1b5e20; padding: 3px 10px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }

		.filename { font-family: monospace; font-size: 12px; color: #37474f; }
		.filename-cell { font-family: monospace; font-size: 11px; color: #37474f; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; max-width: 0; cursor: default; }
		.fecha-cell { font-size: 12px; color: #546e7a; white-space: nowrap; }
		.no-results { text-align: center; padding: 32px; color: #9e9e9e; }

		.action-bar { display: flex; justify-content: flex-end; align-items: center; gap: 8px; margin-bottom: 10px; }
		.btn-dl { display: inline-flex; align-items: center; gap: 6px; }

		/* Contenedor full-width con padding lateral */
		.page-wrap { padding: 16px 24px 32px; max-width: 100%; box-sizing: border-box; }

		/* Anchos de columna */
		table.monitor-table { table-layout: fixed; min-width: 860px; }
		table.monitor-table col.col-check  { width: 40px; }
		table.monitor-table col.col-file   { width: 26%; }
		table.monitor-table col.col-fecha  { width: 130px; }
		table.monitor-table col.col-col1   { width: 90px; }
		table.monitor-table col.col-col2   { width: 90px; }
		table.monitor-table col.col-col3   { width: 90px; }
		table.monitor-table col.col-col4   { width: 100px; }
		table.monitor-table col.col-cuenta { width: 150px; }
		table.monitor-table col.col-estado { width: 100px; }
		table.monitor-table th { padding: 10px 10px; font-size: 11px; }
		table.monitor-table td { padding: 8px 10px; font-size: 12px; }

		/* Cuenta: contenedor scrolleable */
		.cuenta-lista { max-height: 80px; overflow-y: auto; font-family: monospace;
			font-size: 11px; line-height: 1.7; color: #37474f;
			scrollbar-width: thin; scrollbar-color: #b0bec5 transparent; }
		.cuenta-lista::-webkit-scrollbar { width: 4px; }
		.cuenta-lista::-webkit-scrollbar-thumb { background: #b0bec5; border-radius: 2px; }
	</style>
</head>
<body>

<nav>
	<div class="nav-wrapper" style="padding: 0 16px;">
		<a href="index.cfm?mod=archivos" class="brand-logo">
			<i class="material-icons">folder_special</i> Monitor Kiryba
		</a>
		<ul class="right hide-on-med-and-down">
			<li><a href="index.cfm?mod=Pagos">Pagos PDF</a></li>
			<li class="active-tab"><a href="index.cfm?mod=archivos">Archivos</a></li>
			<li><a href="index.cfm?mod=mt940">MT940</a></li>
		</ul>
	</div>
</nav>

<div class="page-wrap">

	<div class="page-header">
		<h5><i class="material-icons tiny" style="vertical-align:middle; margin-right:4px;">insert_drive_file</i>Monitor de archivos de pagos</h5>
		<p><i class="material-icons tiny" style="vertical-align:middle;">schedule</i> Se visualizan los últimos 7 días &nbsp;|&nbsp;
			Servidor Oracle: 10.2.19.50</p>
	</div>

	<!-- Barra de búsqueda -->
	<div class="row search-wrapper" style="margin-bottom: 0;">
		<div class="col s12 m6 l5">
			<div class="input-field">
				<i class="material-icons prefix">search</i>
				<input id="searchInput" type="text" onkeyup="filtrarTabla()" oninput="filtrarTabla()">
				<label for="searchInput">Buscar por nombre de archivo…</label>
			</div>
		</div>
		<div class="col s12 m6 l7" style="display:flex; align-items:center; padding-top:8px;">
			<div class="stats-row">
				<span class="stat-chip stat-total"><i class="material-icons">description</i> Total: <strong id="cntTotal">0</strong></span>
				<span class="stat-chip stat-ok"><i class="material-icons">check_circle</i> Enviados: <strong id="cntOk">0</strong></span>
				<span class="stat-chip stat-pending"><i class="material-icons">pending_actions</i> Pendientes: <strong id="cntPending">0</strong></span>
				<span class="stat-chip stat-error"><i class="material-icons">warning</i> Con diferencia: <strong id="cntError">0</strong></span>
			</div>
		</div>
	</div>

	<form action="descargar_multiples.cfm?ruta=pagos" method="post">
		<div class="action-bar">
			<button type="submit" class="btn blue darken-3 waves-effect waves-light btn-dl">
				<i class="material-icons left">cloud_download</i>Descargar Seleccionados
			</button>
		</div>

		<div class="card-table" style="overflow-x: auto;">
			<table class="monitor-table" id="mainTable">
				<colgroup>
					<col class="col-check">
					<col class="col-file">
					<col class="col-fecha">
					<col class="col-col1">
					<col class="col-col2">
					<col class="col-col3">
					<col class="col-col4">
					<col class="col-cuenta">
					<col class="col-estado">
				</colgroup>
				<thead>
					<tr>
						<th></th>
						<th>Archivo</th>
						<th>Fecha</th>
						<th title="/var/tmp/Kiryba/">Pdte Oracle</th>
						<th title="/var/tmp/Kiryba/Backup">Proc Oracle</th>
						<th title="C:/Interfaces/KIRYBA/Enviar">Pdte Kiryba</th>
						<th title="C:/Interfaces/KIRYBA/Procesado/Enviado">Enviado Kiryba</th>
						<th title="Primeras 3 columnas del archivo (solo archivos TRANSFER)">Cuenta</th>
						<th>Estado</th>
					</tr>
				</thead>
				<tbody id="tableBody">
					<cfoutput query="#lista_archivos2#">
						<cfquery name="buscarProcesado50" dbtype="query">SELECT name,size FROM listaDeArchivosProcesados50 WHERE name = '#name#'</cfquery>
						<cfquery name="buscarPorProcesar50" dbtype="query">SELECT name,size FROM listaDeArchivosPorProcesar50 WHERE name = '#name#'</cfquery>
						<cfquery name="buscarPorProcesarKiryba" dbtype="query">SELECT name,size FROM listaDeArchivosPorProcesar178 WHERE name = '#name#'</cfquery>
						<cfquery name="buscarPorProcesadoKiryba" dbtype="query">SELECT name,size FROM listaDeArchivosProcesados178 WHERE name = '#name#'</cfquery>

						<cfset rowClass = "">
						<cfset estadoLabel = "">
						<cfset estadoChipClass = "">

						<cfif buscarProcesado50.recordcount AND buscarPorProcesadoKiryba.recordcount>
							<cfset diferenciaTamano = buscarPorProcesadoKiryba.size - buscarProcesado50.size>
							<cfif diferenciaTamano NEQ 0>
								<cfset rowClass = "row-error">
								<cfset estadoLabel = "Diferencia: #diferenciaTamano# B">
								<cfset estadoChipClass = "chip-error">
							<cfelse>
								<cfset rowClass = "row-complete">
								<cfset estadoLabel = "Completo">
								<cfset estadoChipClass = "chip-success">
							</cfif>
						<cfelseif buscarPorProcesadoKiryba.recordcount>
							<cfset rowClass = "row-complete">
							<cfset estadoLabel = "Enviado">
							<cfset estadoChipClass = "chip-ok">
						<cfelseif buscarPorProcesar50.recordcount OR buscarProcesado50.recordcount OR buscarPorProcesarKiryba.recordcount>
							<cfset rowClass = "row-pending">
							<cfset estadoLabel = "En proceso">
							<cfset estadoChipClass = "chip-pending">
						</cfif>

						<tr class="#rowClass# data-row">
							<td>
								<Cfif buscarPorProcesadoKiryba.recordcount>
									<label>
										<input type="checkbox" class="filled-in" name="files" value="#name#">
										<span></span>
									</label>
								</Cfif>
							</td>
							<td class="filename-cell" title="#name#">#name#</td>
							<td class="fecha-cell">#dateTimeFormat(fecha,'yyyy-mm-dd HH:nn:ss')#</td>
							<td>
								<Cfif buscarPorProcesar50.recordcount>
									<span class="chip-pending">#numberFormat(buscarPorProcesar50.size,"_")# B</span>
								</Cfif>
							</td>
							<td>
								<Cfif buscarProcesado50.recordcount>
									<span class="chip-ok">#numberFormat(buscarProcesado50.size,"_")# B</span>
								</Cfif>
							</td>
							<td>
								<Cfif buscarPorProcesarKiryba.recordcount>
									<span class="chip-pending">#numberFormat(buscarPorProcesarKiryba.size,"_")# B</span>
								</Cfif>
							</td>
							<td>
								<Cfif buscarPorProcesadoKiryba.recordcount>
									<span class="chip-ok">#numberFormat(buscarPorProcesadoKiryba.size,"_")# B</span>
								</Cfif>
							</td>
							<td>
						<cfset cuentaArchivo = extraerCuentaTransfer(name)>
						<cfif len(trim(cuentaArchivo))>
							<div class="cuenta-lista">#cuentaArchivo#</div>
						</cfif>
					</td>
					<td>
								<cfif len(trim(estadoLabel))>
									<span class="#estadoChipClass#">#estadoLabel#</span>
								</cfif>
							</td>
						</tr>
					</cfoutput>
				</tbody>
			</table>
			<div id="noResults" class="no-results" style="display:none;">
				<i class="material-icons medium" style="color:#bdbdbd;">search_off</i>
				<p>No se encontraron archivos con ese nombre.</p>
			</div>
		</div>
	</form>

</div>

<script src="js/materialize.min.js"></script>
<script>
function filtrarTabla() {
	var valor = document.getElementById('searchInput').value.toLowerCase().trim();
	var rows  = document.querySelectorAll('#tableBody tr.data-row');
	var total = 0, ok = 0, pending = 0, error = 0;

	rows.forEach(function(row) {
		var nombre = row.querySelector('.filename-cell') ? row.querySelector('.filename-cell').textContent.toLowerCase() : '';
		var visible = !valor || nombre.indexOf(valor) !== -1;
		row.style.display = visible ? '' : 'none';
		if (visible) {
			total++;
			if (row.classList.contains('row-complete')) ok++;
			else if (row.classList.contains('row-pending')) pending++;
			else if (row.classList.contains('row-error')) error++;
		}
	});

	document.getElementById('cntTotal').textContent   = total;
	document.getElementById('cntOk').textContent      = ok;
	document.getElementById('cntPending').textContent = pending;
	document.getElementById('cntError').textContent   = error;
	document.getElementById('noResults').style.display = (total === 0) ? '' : 'none';
}

document.addEventListener('DOMContentLoaded', function() {
	filtrarTabla();
	M.AutoInit();
});
</script>
</body>
</html>

<Cfelse>
	<!DOCTYPE html>
	<html lang="es"><head><meta charset="UTF-8"><title>Monitor Kiryba</title>
	<link rel="stylesheet" href="css/materialize.min.css">
	<link rel="stylesheet" href="https://fonts.googleapis.com/icon?family=Material+Icons"></head>
	<body><nav><div class="nav-wrapper blue darken-3" style="padding:0 16px;">
		<a href="index.cfm?mod=archivos" class="brand-logo" style="font-size:16px; display:flex; align-items:center; gap:8px;">
			<i class="material-icons">folder_special</i> Monitor Kiryba</a></div></nav>
	<div class="container" style="padding-top:32px;">
		<div class="card-panel red lighten-4">
			<i class="material-icons" style="vertical-align:middle; color:#c62828;">error</i>
			<strong style="color:#c62828;"> No fue posible conectarse al servidor SFTP de Oracle (10.2.19.50)</strong>
		</div>
	</div></body></html>
</cfif>
