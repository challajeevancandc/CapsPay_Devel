/**
 * Reports - Report Group Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.reports.ReportGroup', {
	extend : 'Ext.data.Model',
	idProperty : 'reportGroupId',
	fields : [
			{
				name : 'reportGroupId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'reportGroupCode',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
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
				name : 'isBreakOnCpjn',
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
				name : 'updateUser',
				type : 'int'
			} ]
});