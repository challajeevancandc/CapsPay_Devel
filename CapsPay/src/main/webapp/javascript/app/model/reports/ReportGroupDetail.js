/**
 * Reports - Report Group Detail Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.ReportGroupDetail', {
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
				name : 'isBreakOnCostCode'
			},
			{
				name : 'reportOrder'
			},
			{
				name : 'batchCopies'
			},
			{
				name : 'editCopies'
			},
			{
				name : 'invoiceCopies'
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
				name : 'updateCount'
			}, {
				name : 'userId'
			}
			, {
				name : 'updateUser'
			}]
});