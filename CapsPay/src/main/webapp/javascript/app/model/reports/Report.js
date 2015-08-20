/**
 * Reports - Report Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.Report', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id', // idReport
				type : 'int'
			},
			{
				name : 'reportName',
				type : 'string'
			},
			{
				name : 'reportCode',
				type : 'string'
			},
			{
				name : 'isKodakReport',
				type : 'int'
			},
			{
				name : 'isCrystalReport',
				type : 'int'
			},
			{
				name : 'isUserCol',
				type : 'int'
			},
			{
				name : 'isExportPdf',
				type : 'int'
			},
			{
				name : 'exportDir',
				type : 'string'
			},
			{
				name : 'fileName',
				type : 'string'
			},
			{
				name : 'reportFormats',
				type : 'string'
			},
			{
				name : 'sproc',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});