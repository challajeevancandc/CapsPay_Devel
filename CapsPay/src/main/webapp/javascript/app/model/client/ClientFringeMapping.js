/**
 * Client - Client Fringe Mapping model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientFringeMapping', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idClient'
			},
			{
				name : 'idFringeRule'
			},
			{
				name : 'idFringeLine'
			},
			{
				name : 'fringeLine'
			},
			{
				name : 'dayKey'
			},
			{
				name : 'mapType'
			},
			{
				name : 'aicpNumber'
			},
			{
				name : 'fromAicpNumber'
			},
			{
				name : 'tk2From'
			},
			{
				name : 'tk3From'
			},
			{
				name : 'tk4From'
			},
			{
				name : 'tk5From'
			},
			{
				name : 'toAicpNumber'
			},
			{
				name : 'tk2To'
			},
			{
				name : 'tk3To'
			},
			{
				name : 'tk4To'
			},
			{
				name : 'tk5To'
			},
			{
				name : 'tk6Val'
			},
			{
				name : 'tk6From'
			},
			{
				name : 'tk6To'
			},
			{
				name : 'tk7Val'
			},
			{
				name : 'tk7From'
			},
			{
				name : 'tk7To'
			},
			{
				name : 'tk8Val'
			},
			{
				name : 'tk8From'
			},
			{
				name : 'tk8To'
			},
			{
				name : 'tk9Val'
			},
			{
				name : 'tk9From'
			},
			{
				name : 'tk9To'
			},
			{
				name : 'tk10Val'
			},
			{
				name : 'tk10From'
			},
			{
				name : 'tk10To'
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