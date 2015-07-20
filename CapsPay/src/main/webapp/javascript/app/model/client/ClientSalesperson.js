/**
 * Client - Client Salesperson model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientSalesperson', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idClientSalesperson'
			},
			{
				name : 'salespersonCode'
			},
			{
				name : 'salespersonName'
			},
			{
				name : 'rateYear1'
			},
			{
				name : 'rateYear2'
			},
			{
				name : 'rateYear3'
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