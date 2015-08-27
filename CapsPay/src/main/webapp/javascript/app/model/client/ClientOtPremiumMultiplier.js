/**
 * Client - Client Truck Loading Date model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientOtPremiumMultiplier', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idClient',
				type : 'int'
			},
			{
				name : 'otPremiumBasedOn',
				type : 'int'
			},
			{
				name : 'htgMult',
				type : 'int'
			},
			{
				name : 'otPremiumMult',
				type : 'int'
			},
			{
				name : 'otPremiumMultDecimal',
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