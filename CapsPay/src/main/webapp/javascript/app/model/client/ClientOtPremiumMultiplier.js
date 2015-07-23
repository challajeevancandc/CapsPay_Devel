/**
 * Client - Client Truck Loading Date model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientOtPremiumMultiplier', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idClient'
			},
			{
				name : 'otPremiumBasedOn'
			},
			{
				name : 'htgMult'
			},
			{
				name : 'otPremiumMult'
			},
			{
				name : 'otPremiumMultDecimal'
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