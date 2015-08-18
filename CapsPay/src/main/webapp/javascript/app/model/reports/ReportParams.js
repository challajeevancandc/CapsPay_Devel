/**
 * Reports - ReportParams Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.ReportParams', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'reportName'
	}, {
		name : 'reportCode'
	}, {
		name : 'idParam'
	}, {
		name : 'displayOrder'
	}, {
		name : 'paramName'
	}, {
		name : 'paramType'
	}, {
		name : 'paramPrompt'
	}, {
		name : 'sourceSql'
	}, {
		name : 'sourceTable'
	}, {
		name : 'sourceDisplayValue'
	}, {
		name : 'sourceReportValue'
	}, {
		name : 'filter'
	}, {
		name : 'dependency'
	}, {
		name : 'isFixed'
	}, {
		name : 'ignoreIfEmpty'
	}, {
		name : 'defaultSql'
	} ]
});