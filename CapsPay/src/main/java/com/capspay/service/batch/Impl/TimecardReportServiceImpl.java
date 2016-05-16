package com.capspay.service.batch.Impl;

import java.io.File;
import java.sql.Connection;
import java.util.HashMap;
import java.util.Map;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import net.sf.jasperreports.engine.JRException;
import net.sf.jasperreports.engine.JasperFillManager;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.utils.reports.ReportUtil;

@PropertySource("file:///var/capspay/login.properties")
public class TimecardReportServiceImpl {

	@Autowired
	Environment environment;

	protected Map<String, String> buildJasperReport(ReportComboDto report, Map<String, String> params) throws JRException {

		String reportName = report.getReportName() + ".jasper";
		String reportDir = environment.getProperty("FILESERVER_RPTPATH");
		String reportFileName = reportDir + reportName;
		String uniqueFilename = ReportUtil.getUniqueFilename(reportName);
		String printFile = uniqueFilename + ".jprint";
		String destinationFile = environment.getProperty("FILESERVER_TMPPATH") + printFile;
		
		Connection connection = null;
		Map<String, String> results = new HashMap<String, String>();
		int dbConnectionNumber = 0;// report.getIsDatabaseConnection(); CHANGE
									// IT
		Object contextConnection = null;

		try {
			Context context = new InitialContext();
			if (dbConnectionNumber > 0) {
				try {
					contextConnection = context.lookup("java:comp/env/jdbc/capspayReport" + dbConnectionNumber);
				} catch (Exception e) {
					dbConnectionNumber = 0;
				}
			}
			if ((dbConnectionNumber == 0) || (contextConnection == null)) {
				contextConnection = context.lookup("java:comp/env/jdbc/capspayReport");
			}

			File reportFile = new File(reportFileName);
			if (!reportFile.exists()) {
				String message = "File " + reportFileName + " not found. The report design must be compiled first.";
				results.put("ERROR", message);
				return results;
			}
			results.put("reportName", printFile);

			Map<String, Object> parameters = new HashMap<String, Object>();
			parameters.put("SUBREPORT_DIR", reportDir);
			// parameters.put("", reportFileName);
			parameters.put("header_key", params.get("header_key") != null ? Long.valueOf(params.get("header_key")).longValue() : null);
			parameters.put("batch_key", Long.valueOf(params.get("batch_key")).longValue());
			parameters.put("only_flagged", Integer.parseInt(params.get("only_flagged")));
			parameters.put("only_having_notes", Integer.parseInt(params.get("only_having_notes")));
			if(params.containsKey("hide_gross") && params.get("hide_gross") != null) {
				parameters.put("hide_gross", Integer.parseInt(params.get("hide_gross")));
			}

			DataSource dataSource = (DataSource) contextConnection;
			connection = dataSource.getConnection();
			connection.setReadOnly(true);
			connection.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			JasperFillManager.fillReportToFile(reportFileName, destinationFile, parameters, connection);

		} catch (Exception e) {
			e.printStackTrace();
		}
		return results;
	}
}
