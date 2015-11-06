/**
 * Client - Client Truck Loading Date model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientOtPremiumMultiplier', {
	extend : 'Ext.data.Model',
	idProperty : 'clientOtPremiumMultiplierId',
	fields : [
			{
				name : 'clientOtPremiumMultiplierId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'otPremiumBasedOn',
				type : 'int'
			},
			{
				name : 'htgMultiplier',
				type : 'int'
			},
			{
				name : 'otPremiumMultiplier',
				type : 'int'
			},
			{
				name : 'otPremiumMultiplierDecimal',
				type : 'float'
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
			},
			{
				name : 'userId',
				type : 'string'
			}]
});