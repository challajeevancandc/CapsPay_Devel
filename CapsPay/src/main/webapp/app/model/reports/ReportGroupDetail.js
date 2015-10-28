/**
 * Reports - Report Group Detail Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.ReportGroupDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'reportGroupDetailId',
	fields : [
			{
				name : 'reportGroupDetailId',
				defaultValue : 0,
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
				name : 'isBreakOnCostCode',
				type : 'int'
			},
			{
				name : 'reportOrder',
				type : 'int'
			},
			{
				name : 'batchCopies',
				type : 'int'
			},
			{
				name : 'editCopies',
				type : 'int'
			},
			{
				name : 'invoiceCopies',
				type : 'int'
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
				name : 'userId',
				type : 'string'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});