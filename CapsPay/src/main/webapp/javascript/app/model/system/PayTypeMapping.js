/**
 * This is PayTypeMapping model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.PayTypeMapping', {
	extend : 'Ext.data.Model',
	idProperty : 'payTypeMappingId',
	fields : [
			{
				name : 'payTypeMappingId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'unionContractId',
				type : 'int'
			},
			{
				name : 'scheduleId',
				type : 'int'
			},
			{
				name : 'scheduleOccupationId',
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
				name : 'workStatusDesc',
				type : 'string'
			},
			/*{
				name : 'actualWork',
				type : 'int'
			},*/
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
				type : 'int'
			},
			{
				name : 'includeGoldHrsInWeeklyGty',
				type : 'int'
			},
			{
				name : 'contractName',
				type : 'string'
			},
			{
				name : 'unionId',
				type : 'int'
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]
});