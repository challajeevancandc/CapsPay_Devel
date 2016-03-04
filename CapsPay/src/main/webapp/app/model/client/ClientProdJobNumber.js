/**
 * Client - Client Prod Job Number model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientProdJobNumber', {
	extend : 'Ext.data.Model',
	idProperty : 'clientProductionJobNumberId',
	fields : [
			{
				name : 'clientProductionJobNumberId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'productionJobNumber',
				type : 'string'
			},
			{
				name : 'productionJobNumberDescription',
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			},{
				name : 'userId',
				type : 'string'
			}]
});