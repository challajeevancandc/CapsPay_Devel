/**
 * Reports - ReportParams Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.ReportParams', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'reportName',
		type : 'string'
	}, {
		name : 'reportCode',
		type : 'string'
	}, {
		name : 'parameterId',
		type : 'int'
	}, {
		name : 'displayOrder',
		type : 'int'
	}, {
		name : 'parameterName',
		type : 'string'
	}, {
		name : 'parameterType',
		type : 'string'
	}, {
		name : 'parameterPrompt',
		type : 'string'
	}, {
		name : 'sourceSql',
		type : 'string'
	}, {
		name : 'sourceTable',
		type : 'string'
	}, {
		name : 'sourceDisplayValue',
		type : 'string'
	}, {
		name : 'sourceReportValue',
		type : 'string'
	}, {
		name : 'filter',
		type : 'string'
	}, {
		name : 'parameterDependency',
		type : 'string'
	}, {
		name : 'isFixedDependent',
		type : 'int'
	}, {
		name : 'isIgnoreIfEmpty',
		type : 'int'
	}, {
		name : 'defaultSql',
		type : 'string'
	}, {
		name : 'defaultValue',
		type : 'string'
	} ]
});