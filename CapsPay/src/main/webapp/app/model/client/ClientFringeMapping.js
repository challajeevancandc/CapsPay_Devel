/**
 * Client - Client Fringe Mapping model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientFringeMapping', {
	extend : 'Ext.data.Model',
	idProperty : 'clientFringeMappingId',
	fields : [
			{
				name : 'clientFringeMappingId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'fringeRuleId',
				type : 'int'
			},
			{
				name : 'fringeTypeId',
				type : 'int'
			},
			{
				name : 'fringeType',
				type : 'string'
			},
			{
				name : 'dayKeys',
				type : 'string'
			},
			{
				name : 'mapType',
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
				name : 'tk1From',
				type : 'string'
			},
			{
				name : 'tk2From',
				type : 'string'
			},
			{
				name : 'tk3From',
				type : 'string'
			},
			{
				name : 'tk4From',
				type : 'string'
			},
			{
				name : 'tk5From',
				type : 'string'
			},
			{
				name : 'tk1To',
				type : 'string'
			},
			{
				name : 'tk2To',
				type : 'string'
			},
			{
				name : 'tk3To',
				type : 'string'
			},
			{
				name : 'tk4To',
				type : 'string'
			},
			{
				name : 'tk5To',
				type : 'string'
			},
			{
				name : 'tk6Val',
				type : 'string'
			},
			{
				name : 'tk6From',
				type : 'string'
			},
			{
				name : 'tk6To',
				type : 'string'
			},
			{
				name : 'tk7Val',
				type : 'string'
			},
			{
				name : 'tk7From',
				type : 'string'
			},
			{
				name : 'tk7To',
				type : 'string'
			},
			{
				name : 'tk8Val',
				type : 'string'
			},
			{
				name : 'tk8From',
				type : 'string'
			},
			{
				name : 'tk8To',
				type : 'string'
			},
			{
				name : 'tk9Val',
				type : 'string'
			},
			{
				name : 'tk9From',
				type : 'string'
			},
			{
				name : 'tk9To',
				type : 'string'
			},
			{
				name : 'tk10Val',
				type : 'string'
			},
			{
				name : 'tk10From',
				type : 'string'
			},
			{
				name : 'tk10To',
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			}, {
				name : 'userId',
				type : 'string'
			} ]
});