/**
 * ChangeOfDay model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.ChangeOfDayDetail', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idhgChangeOfDayRule'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			}, {
				name : 'changeInto'
			}, {
				name : 'inTimeOfDay'
			}, {
				name : 'elapsedHrs'
			}, {
				name : 'elapsedHrsCondition'
			}, {
				name : 'affectsCurrentDay'
			}, {
				name : 'processOption'
			}, {
				name : 'changeOut'
			}, {
				name : 'outTimeOfDay'
			}, {
				name : 'deleted'
			} ]
});