/**
 * Client - Client Prod Job Number model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientProdJobNumber', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'prodJobNum'
			},
			{
				name : 'description'
			},
			{
				name : 'deleted'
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