
<cfinclude template="funciones_mt940.cfm">

<cfdirectory
	directory="C:/Interfaces/KIRYBA/Recibido_kiryba"
	action="list"
	recurse="yes"
	type="file"
	filter="AFALTMS.*|*.txt"
	name="listaDeArchivosPorProcesar178">

<cfdirectory
	directory="C:/Interfaces/KIRYBA/Procesado/Recibido"
	action="list"
	recurse="yes"
	type="file"
	filter="AFALTMS.*|*.txt"
	name="listaDeArchivosProcesados178">


<cfftp action = "open"
    username = "oracle"
    connection = "ConexionSFTP152"
    password = "v9XJS<9""R-K_##E"
    server = "10.2.19.152"
    secure = "yes" />


<cfif cfftp.succeeded>

	<cfftp action="listDir"
		name="listaDeArchivostmp"
		directory="/var/tmp"
		timeout="90"
		connection = "ConexionSFTP152" />


	<!--- Abre conexion sftp con Kiriba --->
	<cfftp action = "open"
	      username = "AFALTMS"
	      connection = "ConexionSFTPKiriba"
	      password = "X9e4f##rSm4Wy"
	      server = "ftp1.opal.treasury-factory.com"
	      secure = "yes"
	      <!---fingerprint = "fb:e1:8b:3c:8f:f9:5e:da:2c:67:e8:45:e2:0b:63:a3"--->
	      />
	<cfif cfftp.succeeded>

		<cfftp action="listDir"
			name="listaDeArchivosKyribaOut"
			directory="/out"
			timeout="90"
			connection = "ConexionSFTPKiriba" />


		<cfquery name="listaDeArchivosTEM152" dbtype="query">
			SELECT  name,LASTMODIFIED as fecha,type,length as size  FROM listaDeArchivostmp WHERE ((NAME LIKE '%AFALTMS.NC4.%' AND NAME LIKE '%940%') OR (NAME LIKE '%AFALTMS.NC4.%' AND NAME LIKE '%STMT%') or NAME LIKE '%STAT_PAGOS%') AND LASTMODIFIED >= '#dateFormat(DateAdd("d", -7, now()),"yyyy-mm-dd")#'
		</cfquery>

		<cfquery name="listaDeArchivosInKyriba" dbtype="query">
			SELECT  name,LASTMODIFIED as fecha,type,length as size  FROM listaDeArchivosKyribaOut
		</cfquery>


		<cfquery name="listaDeArchivoPorProcesar178" dbtype="query">
			SELECT name,dateLastModified as fecha,type,size FROM listaDeArchivosPorProcesar178 where dateLastModified >= '#dateFormat(DateAdd("d", -7, now()),"yyyy-mm-dd")#'
		</cfquery>


		<cfquery name="listaDeArchivoProcesados178" dbtype="query">
			SELECT name,dateLastModified as fecha,type,size FROM listaDeArchivosProcesados178 where dateLastModified >= '#dateFormat(DateAdd("d", -7, now()),"yyyy-mm-dd")#'
		</cfquery>

		<cfquery name="lista_archivos" dbtype="query">
			select name,fecha,type from listaDeArchivosTEM152 UNION
			select name,fecha,type from listaDeArchivosInKyriba UNION
			select name,fecha,type from listaDeArchivoPorProcesar178 UNION
			select name,fecha,type from listaDeArchivoProcesados178
		</cfquery>


		<cfquery name="lista_archivos2" dbtype="query">
			select name,min(fecha) as fecha from lista_archivos WHERE type = 'File' AND name like 'AFALTMS%' group by name order by fecha desc
		</cfquery>

<!DOCTYPE html>
<html lang="es">
<head>
	<meta charset="UTF-8">
	<title>Monitor Kiryba — MT940</title>
	<meta name="viewport" content="width=device-width, initial-scale=1">
	<link rel="stylesheet" href="css/materialize.min.css">
	<link rel="stylesheet" href="https://fonts.googleapis.com/icon?family=Material+Icons">
	<style>
		body { background-color: #eceff1; font-family: 'Roboto', sans-serif; }

		nav { background-color: #1565c0; }
		nav .brand-logo { font-size: 16px; display: flex; align-items: center; gap: 8px; }
		nav ul li a { font-size: 13px; }
		nav ul li.active-tab a { border-bottom: 3px solid #fff; font-weight: 600; }

		/* Contenedor full-width con padding lateral */
		.page-wrap { padding: 16px 24px 32px; max-width: 100%; box-sizing: border-box; }

		.page-header { padding: 0 0 8px; }
		.page-header h5 { color: #1565c0; margin: 0 0 4px; font-weight: 500; }
		.page-header p { color: #78909c; font-size: 13px; margin: 0; }

		.search-wrapper { margin: 12px 0 0; }
		.search-wrapper .input-field { margin: 0; }

		.stats-row { margin: 8px 0 12px; display: flex; gap: 8px; flex-wrap: wrap; }
		.stat-chip { display: inline-flex; align-items: center; gap: 4px; padding: 5px 12px;
			border-radius: 16px; font-size: 12px; font-weight: 500; }
		.stat-chip i { font-size: 14px !important; }
		.stat-total   { background: #e3f2fd; color: #1565c0; }
		.stat-ok      { background: #e8f5e9; color: #2e7d32; }
		.stat-pending { background: #fff8e1; color: #f57f17; }
		.stat-error   { background: #ffebee; color: #c62828; }

		/* Tabla con scroll horizontal */
		.card-table { background: #fff; border-radius: 4px; box-shadow: 0 1px 4px rgba(0,0,0,0.15); overflow-x: auto; width: 100%; }
		table.monitor-table { width: 100%; border-collapse: collapse; table-layout: fixed; min-width: 860px; }
		table.monitor-table col.col-check  { width: 40px; }
		table.monitor-table col.col-file   { width: 28%; }
		table.monitor-table col.col-fecha  { width: 130px; }
		table.monitor-table col.col-kyriba { width: 80px; }
		table.monitor-table col.col-proc   { width: 110px; }
		table.monitor-table col.col-env    { width: 110px; }
		table.monitor-table col.col-oracle { width: 110px; }
		table.monitor-table col.col-cuentas{ width: 130px; }
		table.monitor-table col.col-estado { width: 120px; }
		table.monitor-table thead tr { background: #e3f2fd; }
		table.monitor-table th { color: #1565c0; padding: 10px 10px; font-size: 11px;
			font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; white-space: nowrap; overflow: hidden; }
		table.monitor-table td { padding: 8px 10px; border-bottom: 1px solid #f0f0f0; font-size: 12px; vertical-align: middle; }
		table.monitor-table tbody tr:last-child td { border-bottom: none; }
		table.monitor-table tbody tr:hover td { background-color: #f5f5f5; }

		.row-complete td { background-color: #f1f8e9 !important; }
		.row-complete:hover td { background-color: #dcedc8 !important; }
		.row-pending td  { background-color: #fffde7 !important; }
		.row-pending:hover td  { background-color: #fff9c4 !important; }
		.row-error td    { background-color: #fff3e0 !important; }
		.row-error:hover td    { background-color: #ffe0b2 !important; }

		.chip-ok      { background: #c8e6c9; color: #1b5e20; padding: 3px 8px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }
		.chip-pending { background: #fff9c4; color: #f57f17; padding: 3px 8px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; border: 1px solid #f9a825; }
		.chip-error   { background: #ffccbc; color: #bf360c; padding: 3px 8px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }
		.chip-success { background: #b9f6ca; color: #1b5e20; padding: 3px 8px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }
		.chip-kyriba  { background: #e8eaf6; color: #283593; padding: 3px 8px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }

		/* Nombre de archivo: truncado con tooltip */
		.filename-cell { font-family: monospace; font-size: 11px; color: #37474f;
			overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
			max-width: 0; cursor: default; }

		.fecha-cell { font-size: 11px; color: #546e7a; white-space: nowrap; }
		.no-results { text-align: center; padding: 32px; color: #9e9e9e; }
		.action-bar { display: flex; justify-content: flex-end; align-items: center; gap: 8px; margin-bottom: 10px; }

		/* Cuentas: lista en contenedor scrolleable */
		.cuentas-lista { max-height: 90px; overflow-y: auto; font-family: monospace;
			font-size: 11px; line-height: 1.7; color: #37474f;
			scrollbar-width: thin; scrollbar-color: #b0bec5 transparent; }
		.cuentas-lista::-webkit-scrollbar { width: 4px; }
		.cuentas-lista::-webkit-scrollbar-thumb { background: #b0bec5; border-radius: 2px; }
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
			<li><a href="index.cfm?mod=archivos">Archivos</a></li>
			<li class="active-tab"><a href="index.cfm?mod=mt940">MT940</a></li>
		</ul>
	</div>
</nav>

<div class="page-wrap">

	<div class="page-header">
		<h5><i class="material-icons tiny" style="vertical-align:middle; margin-right:4px;">account_balance</i>Monitor de archivos MT940</h5>
		<p><i class="material-icons tiny" style="vertical-align:middle;">schedule</i> Se visualizan los últimos 7 días &nbsp;|&nbsp;
			Oracle EBS: 10.2.19.152 &nbsp;|&nbsp; Kyriba: ftp1.opal.treasury-factory.com</p>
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
				<span class="stat-chip stat-ok"><i class="material-icons">check_circle</i> En EBS: <strong id="cntOk">0</strong></span>
				<span class="stat-chip stat-pending"><i class="material-icons">pending_actions</i> Pendientes: <strong id="cntPending">0</strong></span>
				<span class="stat-chip stat-error"><i class="material-icons">warning</i> Con diferencia: <strong id="cntError">0</strong></span>
			</div>
		</div>
	</div>

	<form action="descargar_multiples.cfm?ruta=mt940" method="post">
		<div class="action-bar">
			<button type="submit" class="btn blue darken-3 waves-effect waves-light">
				<i class="material-icons left">cloud_download</i>Descargar Seleccionados
			</button>
		</div>

		<div class="card-table" style="overflow-x: auto;">
			<table class="monitor-table" id="mainTable">
				<colgroup>
					<col class="col-check">
					<col class="col-file">
					<col class="col-fecha">
					<col class="col-kyriba">
					<col class="col-proc">
					<col class="col-env">
					<col class="col-oracle">
					<col class="col-cuentas">
					<col class="col-estado">
				</colgroup>
				<thead>
					<tr>
						<th></th>
						<th>Archivo</th>
						<th>Fecha</th>
						<th title="Kyriba /out">Kyriba</th>
						<th title="C:/Interfaces/KIRYBA/Recibido_kiryba">Por Procesar</th>
						<th title="C:/Interfaces/KIRYBA/Procesado/Recibido">Enviados EBS</th>
						<th title="/var/tmp en Oracle EBS">En Oracle EBS</th>
						<th title="Cuentas extraídas del tag :25: del archivo MT940">Cuentas</th>
						<th>Estado</th>
					</tr>
				</thead>
				<tbody id="tableBody">
					<cfoutput query="#lista_archivos2#">
						<cfquery name="buscarArchivosKyriba" dbtype="query">SELECT name,size FROM listaDeArchivosInKyriba WHERE name = '#name#'</cfquery>
						<cfquery name="buscarPorPorProcesar178" dbtype="query">SELECT name,size FROM listaDeArchivoPorProcesar178 WHERE name = '#name#'</cfquery>
						<cfquery name="buscarPorProcesados178" dbtype="query">SELECT name,size FROM listaDeArchivoProcesados178 WHERE name = '#name#'</cfquery>
						<cfquery name="buscarArchivos152" dbtype="query">SELECT name,size FROM listaDeArchivosTEM152 WHERE name = '#name#'</cfquery>

						<cfset rowClass = "">
						<cfset estadoLabel = "">
						<cfset estadoChipClass = "">

						<cfif buscarPorProcesados178.recordcount AND buscarArchivos152.recordcount>
							<cfset diferenciaTamano = buscarPorProcesados178.size - buscarArchivos152.size>
							<cfif diferenciaTamano NEQ 0>
								<cfset rowClass = "row-error">
								<cfset estadoLabel = "Diferencia: #diferenciaTamano# B">
								<cfset estadoChipClass = "chip-error">
							<cfelse>
								<cfset rowClass = "row-complete">
								<cfset estadoLabel = "Completo">
								<cfset estadoChipClass = "chip-success">
							</cfif>
						<cfelseif buscarArchivos152.recordcount>
							<cfset rowClass = "row-complete">
							<cfset estadoLabel = "En Oracle EBS">
							<cfset estadoChipClass = "chip-ok">
						<cfelseif buscarPorPorProcesar178.recordcount OR buscarPorProcesados178.recordcount OR buscarArchivosKyriba.recordcount>
							<cfset rowClass = "row-pending">
							<cfset estadoLabel = "En proceso">
							<cfset estadoChipClass = "chip-pending">
						</cfif>

						<tr class="#rowClass# data-row">
							<td>
								<Cfif buscarPorProcesados178.recordcount>
									<label>
										<input type="checkbox" class="filled-in" name="files" value="#name#">
										<span></span>
									</label>
								</Cfif>
							</td>
							<td class="filename-cell" title="#name#">#name#</td>
							<td class="fecha-cell">#dateTimeFormat(fecha,'yyyy-mm-dd HH:nn:ss')#</td>
							<td>
								<Cfif buscarArchivosKyriba.recordcount>
									<span class="chip-kyriba">#numberFormat(buscarArchivosKyriba.size,"_")# B</span>
								</Cfif>
							</td>
							<td>
								<Cfif buscarPorPorProcesar178.recordcount>
									<span class="chip-pending">#numberFormat(buscarPorPorProcesar178.size,"_")# B</span>
								</Cfif>
							</td>
							<td>
								<Cfif buscarPorProcesados178.recordcount>
									<span class="chip-ok">#numberFormat(buscarPorProcesados178.size,"_")# B</span>
								</Cfif>
							</td>
							<td>
								<Cfif buscarArchivos152.recordcount>
									<span class="chip-ok">#numberFormat(buscarArchivos152.size,"_")# B</span>
								</Cfif>
							</td>
							<td style="font-family:monospace; font-size:11px; line-height:1.8;">
								<cfset cuentasArchivo = extraerCuentasMT940(name)>
								<cfif len(trim(cuentasArchivo))>#cuentasArchivo#</cfif>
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
			<div class="card-panel orange lighten-4">
				<i class="material-icons" style="vertical-align:middle; color:#e65100;">warning</i>
				<strong style="color:#e65100;"> No fue posible conectarse al servidor SFTP de Kyriba</strong>
			</div>
		</div></body></html>
	</cfif>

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
			<strong style="color:#c62828;"> No fue posible conectarse al servidor SFTP de Oracle (10.2.19.152)</strong>
		</div>
	</div></body></html>
</cfif>
