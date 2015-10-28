/**
 * This is PayTypeMapping model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.PayTypeMapping', {
	extend : 'Ext.data.Model',
	idProperty : 'grossMappingId',
	fields : [
			{
				name : 'grossMappingId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'htgPayCode',
				type : 'string'
			},
			{
				name : 'payTypeCode',
				type : 'string'
			},
			{
				name : 'sortOrder',
				type : 'int'
			},
			{
				name : 'mealPenalty',
				type : 'int'
			},
			{
				name : 'multiplier',
				type : 'int'
			},
			{
				name : 'workStatusDescription',
				type : 'string'
			},
			{
				name : 'actualWork',
				type : 'int'
			},
			{
				name : 'pensionable',
				type : 'int'
			},
			{
				name : 'compable',
				type : 'int'
			},
			{
				name : 'billable',
				type : 'int'
			},
			{
				name : 'holidayable',
				type : 'int'
			},
			{
				name : 'vacationable',
				type : 'int'
			},
			{
				name : 'taxable',
				type : 'int'
			},
			{
				name : 'dayNumber',
				type : 'string'
			},
			{
				name : 'includeGoldHrsInWeeklyGty',
				type : 'string'
			},
			{
				name : 'contractName',
				type : 'string'
			},
			{
				name : 'unionId',
				type : 'string'
			},
			{
				name : 'scheduleName',
				type : 'string'
			},
			{
				name : 'occupationCode',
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
				name : 'updateId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]
});