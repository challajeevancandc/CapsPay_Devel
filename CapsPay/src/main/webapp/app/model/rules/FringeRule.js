/**
 * Fringe Rule model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeRule', {
	extend : 'Ext.data.Model',
	idProperty : 'fringeRuleId',
	fields : [
			{
				name : 'fringeRuleId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'fringeCode',
				type : 'string'
			},
			{
				name : 'fringeDescription',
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