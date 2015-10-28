/**
 * NightPremium model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.NightPremium', {
	extend : 'Ext.data.Model',
	idProperty : 'nightPremiumId',
	fields : [
			{
				name : 'nightPremiumId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'nightPremiumName',
				type : 'string'
			},
			{
				name : 'description',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});