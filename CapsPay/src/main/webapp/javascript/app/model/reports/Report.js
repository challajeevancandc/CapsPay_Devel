/**
 * Reports - Report Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.Report', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id' //idReport
	}, {
		name : 'reportName'
	}, {
		name : 'reportCode'
	}, {
		name : 'isKodakReport'
	}, {
		name : 'isCrystalReport'
	}, {
		name : 'isUserCol'
	}, {
		name : 'isExportPdf'
	}, {
		name : 'exportDir'
	}, {
		name : 'fileName'
	}, {
		name : 'reportFormats'
	}, {
		name : 'sproc'
	} ]
});