
<cfdirectory
	directory="C:/Interfaces/KIRYBA/Recibido_kiryba"
	action="list"
	recurse="yes"
	type="file"
	filter="ScotiaComp.*|*.PDF"
	name="listaDeArchivosPorProcesar178">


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


	<cfquery name="listaDeArchivosInKyriba" dbtype="query">
		SELECT  name,LASTMODIFIED as fecha,type,length as size  FROM listaDeArchivosKyribaOut
	</cfquery>


	<cfquery name="listaDeArchivoPorProcesar178" dbtype="query">
		SELECT name,dateLastModified as fecha,type,size FROM listaDeArchivosPorProcesar178 where dateLastModified >= '#dateFormat(DateAdd("d", -7, now()),"yyyy-mm-dd")#'
	</cfquery>


	<cfquery name="lista_archivos" dbtype="query">
		select name,fecha,type from listaDeArchivosInKyriba UNION
		select name,fecha,type from listaDeArchivoPorProcesar178
	</cfquery>


	<cfquery name="lista_archivos2" dbtype="query">
		select name,min(fecha) as fecha from lista_archivos WHERE type = 'File' AND name like 'ScotiaComp%' group by name order by fecha desc
	</cfquery>

<!DOCTYPE html>
<html lang="es">
<head>
	<meta charset="UTF-8">
	<title>Monitor Kiryba — Pagos PDF</title>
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

		.stats-row { margin: 8px 0 12px; display: flex; gap: 8px; flex-wrap: wrap; }
		.stat-chip { display: inline-flex; align-items: center; gap: 4px; padding: 5px 12px;
			border-radius: 16px; font-size: 12px; font-weight: 500; }
		.stat-chip i { font-size: 14px !important; }
		.stat-total   { background: #e3f2fd; color: #1565c0; }
		.stat-ok      { background: #e8f5e9; color: #2e7d32; }
		.stat-pending { background: #fff8e1; color: #f57f17; }

		.card-table { background: #fff; border-radius: 4px; box-shadow: 0 1px 4px rgba(0,0,0,0.15); overflow: hidden; }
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

		.chip-ok      { background: #c8e6c9; color: #1b5e20; padding: 3px 10px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }
		.chip-pending { background: #fff9c4; color: #f57f17; padding: 3px 10px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; border: 1px solid #f9a825; }
		.chip-kyriba  { background: #e8eaf6; color: #283593; padding: 3px 10px; border-radius: 12px; font-size: 11px; white-space: nowrap; display: inline-block; }

		.filename { font-family: monospace; font-size: 12px; color: #37474f; }
		.filename-cell { font-family: monospace; font-size: 11px; color: #37474f; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; max-width: 0; cursor: default; }
		.fecha-cell { font-size: 12px; color: #546e7a; white-space: nowrap; }
		.no-results { text-align: center; padding: 32px; color: #9e9e9e; }

		.action-bar { display: flex; justify-content: flex-end; margin-bottom: 10px; }
	</style>
</head>
<body>

<nav>
	<div class="nav-wrapper" style="padding: 0 16px;">
		<a href="index.cfm?mod=Pagos" class="brand-logo">
			<i class="material-icons">folder_special</i> Monitor Kiryba
		</a>
		<ul class="right hide-on-med-and-down">
			<li class="active-tab"><a href="index.cfm?mod=Pagos">Pagos PDF</a></li>
			<li><a href="index.cfm?mod=archivos">Archivos</a></li>
			<li><a href="index.cfm?mod=mt940">MT940</a></li>
		</ul>
	</div>
</nav>

<div class="page-wrap">

	<div class="page-header">
		<h5><i class="material-icons tiny" style="vertical-align:middle; margin-right:4px;">picture_as_pdf</i>Monitor de archivos — Pagos PDF</h5>
		<p><i class="material-icons tiny" style="vertical-align:middle;">schedule</i> Se visualizan los últimos 7 días &nbsp;|&nbsp;
			Kyriba: ftp1.opal.treasury-factory.com</p>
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
				<span class="stat-chip stat-ok"><i class="material-icons">check_circle</i> Por procesar: <strong id="cntOk">0</strong></span>
				<span class="stat-chip stat-pending"><i class="material-icons">pending_actions</i> Solo en Kyriba: <strong id="cntPending">0</strong></span>
			</div>
		</div>
	</div>

	<form action="descargar_multiples.cfm?ruta=recibidos" method="post">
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
				</colgroup>
				<thead>
					<tr>
						<th></th>
						<th>Archivo</th>
						<th>Fecha</th>
						<th title="Kyriba /out">Kyriba</th>
						<th title="C:/Interfaces/KIRYBA/Recibido_kiryba">Por Procesar</th>
					</tr>
				</thead>
				<tbody id="tableBody">
					<cfoutput query="#lista_archivos2#">
						<cfquery name="buscarArchivosKyriba" dbtype="query">
							SELECT name,size FROM listaDeArchivosInKyriba WHERE name = '#name#'
						</cfquery>
						<cfquery name="buscarPorPorProcesar178" dbtype="query">
							SELECT name,size FROM listaDeArchivoPorProcesar178 WHERE name = '#name#'
						</cfquery>

						<cfset rowClass = buscarPorPorProcesar178.recordcount ? "row-complete" : "row-pending">

						<tr class="#rowClass# data-row">
							<td>
								<label>
									<input type="checkbox" class="filled-in" name="files" value="#name#">
									<span></span>
								</label>
							</td>
							<td class="filename">#name#</td>
							<td class="fecha-cell">#dateTimeFormat(fecha,'yyyy-mm-dd HH:nn:ss')#</td>
							<td>
								<cfif buscarArchivosKyriba.recordcount>
									<span class="chip-kyriba">#numberFormat(buscarArchivosKyriba.size,"_")# B</span>
								</cfif>
							</td>
							<td>
								<cfif buscarPorPorProcesar178.recordcount>
									<span class="chip-ok">#numberFormat(buscarPorPorProcesar178.size,"_")# B</span>
								<cfelse>
									<span style="color:#9e9e9e; font-size:12px;">—</span>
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
	var total = 0, ok = 0, pending = 0;

	rows.forEach(function(row) {
		var nombre = row.querySelector('.filename-cell') ? row.querySelector('.filename-cell').textContent.toLowerCase() : '';
		var visible = !valor || nombre.indexOf(valor) !== -1;
		row.style.display = visible ? '' : 'none';
		if (visible) {
			total++;
			if (row.classList.contains('row-complete')) ok++;
			else pending++;
		}
	});

	document.getElementById('cntTotal').textContent   = total;
	document.getElementById('cntOk').textContent      = ok;
	document.getElementById('cntPending').textContent = pending;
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
		<a href="index.cfm?mod=Pagos" class="brand-logo" style="font-size:16px; display:flex; align-items:center; gap:8px;">
			<i class="material-icons">folder_special</i> Monitor Kiryba</a></div></nav>
	<div class="container" style="padding-top:32px;">
		<div class="card-panel orange lighten-4">
			<i class="material-icons" style="vertical-align:middle; color:#e65100;">warning</i>
			<strong style="color:#e65100;"> No fue posible conectarse al servidor SFTP de Kyriba</strong>
		</div>
	</div></body></html>
</cfif>
