/**
 * 	Reports - Report Group Model 
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.ReportGroup', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'reportGroupCode'
			},
			{
				name : 'description'
			},
			{
				name : 'editCopies'
			},
			{
				name : 'invoiceCopies'
			},
			{
				name : 'breakOnCPJN'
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
				name : 'updateUser'
			} ]
});