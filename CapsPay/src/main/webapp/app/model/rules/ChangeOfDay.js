/**
 * ChangeOfDay model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.ChangeOfDay', {
	extend : 'Ext.data.Model',
	idProperty : 'changeOfDayRuleId',
	fields : [
			{
				name : 'changeOfDayRuleId',
				type : 'int'
			},
			{
				name : 'ruleName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'isActive',
				type : 'int'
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			},{
				name : 'userId',
				type : 'string'
			}
			],
			hasMany : 'CapsPay.model.rules.ChangeOfDayDetail'
});