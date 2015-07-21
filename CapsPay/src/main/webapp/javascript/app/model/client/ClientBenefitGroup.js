/**
 * Client - Client Benefit Group model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientBenefitGroup', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idBenefitGroup'
			},
			{
				name : 'benefitGroup'
			},
			{
				name : 'description'
			},
			{
				name : 'benefitGroupId'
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