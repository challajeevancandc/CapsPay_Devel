/**
 * ChangeOfDay model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.ChangeOfDayDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'changeOfDayRuleDetailId',
	fields : [
	          /* Change Of Day Rule Datials*/
			{
				name : 'changeOfDayRuleDetailId',
				type : 'int'
			},
			{
				name : 'changeOfDayRuleId',
				type : 'int'
			},
			
			{
				name : 'inTimeOfDay',
				type : 'float'
			},
			{
				name : 'outTimeOfDay',
				type : 'float'
			},
			{
				name : 'isChangeInto',
				type : 'int'
			},
			{
				name : 'isChangeOut',
				type : 'int'
			},
			{
				name : 'elapsedHours',
				type : 'int'
			},
			{
				name : 'elapsedHoursCondition',
				type : 'string'
			},
			{
				name : 'isAffectsCurrentDay',
				type : 'int'
			},
			{
				name : 'processOption',
				type : 'string'
			},
			{
				name : 'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			}
			]
});