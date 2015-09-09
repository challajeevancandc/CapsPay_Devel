/**
 * ChangeOfDay model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.ChangeOfDay', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'changeOfDayId',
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			},
			
			/* Change Of Day Rule Datials*/
			{
				name : 'inTimeOfDay',
				type : 'float'
			},
			{
				name : 'outTimeOfDay',
				type : 'float'
			},
			{
				name : 'changeInto',
				type : 'int'
			},
			{
				name : 'changeOut',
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
				name : 'affectsCurrentDay',
				type : 'int'
			},
			{
				name : 'processOption',
				type : 'string'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			}
			]
});