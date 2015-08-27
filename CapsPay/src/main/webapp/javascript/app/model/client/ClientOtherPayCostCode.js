/**
 * Client - Client Other Cost Code model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientOtherPayCostCode', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idContract',
				type : 'int'
			},
			{
				name : 'idUnionContract',
				type : 'int'
			},
			{
				name : 'idSchedule',
				type : 'int'
			},
			{
				name : 'idScheduleOccupation',
				type : 'int'
			},
			{
				name : 'idUnionJurisdiction',
				type : 'int'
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
				name : 'occCode',
				type : 'string'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'budget',
				type : 'string'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'prod',
				type : 'string'
			},
			{
				name : 'isOtherPayDefinition',
				type : 'int'
			},
			{
				name : 'otherPayCode',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});