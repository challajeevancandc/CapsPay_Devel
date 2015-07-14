/**
 * Reports - Report Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.Report', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'reportName'
			},
			{
				name : 'reportCode'
			},
			{
				name : 'isKodakReport'
			},
			{
				name : 'isUserCol'
			},
			{
				name : 'isExportPdf'
			},
			{
				name : 'exportDir'
			} ]
});