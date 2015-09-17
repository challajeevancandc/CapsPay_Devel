/**
 * Client - Client Gross Cost Code model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientGrossCostCode', {
	extend : 'Ext.data.Model',
	idProperty : 'clientGrossCostCodeId',
	fields : [
			{
				name : 'clientGrossCostCodeId',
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
				name : 'multiplier',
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
				name : 'schedule',
				type : 'string'
			},
			{
				name : 'occupationCode',
				type : 'string'
			},
			{
				name : 'dayNumber',
				type : 'string'
			},
			{
				name : 'dayOfWeek',
				type : 'string'
			},
			{
				name : 'tk1Val',
				type : 'string'
			},
			{
				name : 'tk2Val',
				type : 'string'
			},
			{
				name : 'tk3Val',
				type : 'string'
			},
			{
				name : 'tk4Val',
				type : 'string'
			},
			{
				name : 'tk5Val',
				type : 'string'
			},
			{
				name : 'tk6Val',
				type : 'string'
			},
			{
				name : 'tk7Val',
				type : 'string'
			},
			{
				name : 'tk8Val',
				type : 'string'
			},
			{
				name : 'tk9Val',
				type : 'string'
			},
			{
				name : 'tk10Val',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'sortOrder',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});