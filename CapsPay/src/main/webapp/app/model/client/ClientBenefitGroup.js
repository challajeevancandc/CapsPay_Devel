/**
 * Client - Client Benefit Group model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientBenefitGroup', {
	extend : 'Ext.data.Model',
	idProperty : 'clientBenefitGroupId',
	fields : [
			{
				name : 'clientBenefitGroupId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'benefitGroupId',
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
				name : 'benefitGrpId',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}
			 ]
});