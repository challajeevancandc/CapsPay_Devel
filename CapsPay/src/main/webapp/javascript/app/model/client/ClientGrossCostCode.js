/**
 * Client - Client Gross Cost Code model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientGrossCostCode', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idContract'
			},
			{
				name : 'idUnionContract'
			},
			{
				name : 'idSchedule'
			},
			{
				name : 'idScheduleOccupation'
			},
			{
				name : 'htgPayCode'
			},
			{
				name : 'mult'
			},
			{
				name : 'contractName'
			},
			{
				name : 'unionId'
			},
			{
				name : 'schedule'
			},
			{
				name : 'occCode'
			},
			{
				name : 'dayNumber'
			},
			{
				name : 'dayOfWeek'
			},
			{
				name : 'aicpNumber'
			},
			{
				name : 'tk1Val'
			},
			{
				name : 'tk2Val'
			},
			{
				name : 'tk3Val'
			},
			{
				name : 'tk4Val'
			},
			{
				name : 'tk6Val'
			},
			{
				name : 'tk7Val'
			},
			{
				name : 'tk8Val'
			},
			{
				name : 'tk9Val'
			},
			{
				name : 'tk10Val'
			},
			{
				name : 'sortOrder'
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
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});