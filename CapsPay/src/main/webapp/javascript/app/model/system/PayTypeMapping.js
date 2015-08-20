/**
 * This is PayTypeMapping model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.PayTypeMapping', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idcontract',
				type : 'int'
			},
			{
				name : 'idunioncontract',
				type : 'int'
			},
			{
				name : 'idschedule',
				type : 'int'
			},
			{
				name : 'idscheduleoccupation',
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
				name : 'gMult',
				type : 'int'
			},
			{
				name : 'workStatusDesc',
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
				type : 'int'
			},
			{
				name : 'inclGoldHrsInWeeklyGty',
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
				name : 'occCode',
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]
});