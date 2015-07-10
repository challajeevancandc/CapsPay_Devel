/**
 * Billing Sui model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.BillingSui', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'ideor'
			},
			{
				name : 'idclient'
			},
			{
				name : 'state'
			},
			{
				name : 'rate'
			},
			{
				name : 'year'
			},
			{
				name : 'includeOtherStateSuiWagesInYtd'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			},
			{
				name : 'importDateTime'
			},
			{
				name : 'importFileName'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'createDatetime'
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
				name : 'updateUser'
			} ]
});