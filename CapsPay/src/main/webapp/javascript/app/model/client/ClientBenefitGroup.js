/**
 * Client - Client Benefit Group model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientBenefitGroup', {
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
				name : 'idBenefitGroup',
				type : 'int'
			},
			{
				name : 'benefitGroup',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'benefitGroupId',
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