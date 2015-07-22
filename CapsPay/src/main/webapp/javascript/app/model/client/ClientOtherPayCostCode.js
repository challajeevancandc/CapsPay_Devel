/**
 * Client - Client Other Cost Code model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientOtherPayCostCode', {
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
				name : 'idUnionJurisdiction'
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
				name : 'contractType'
			},
			{
				name : 'budget'
			},
			{
				name : 'workZone'
			},
			{
				name : 'prod'
			},
			{
				name : 'isOtherPayDefinition'
			},
			{
				name : 'otherPayCode'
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
				name : 'tk5Val'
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