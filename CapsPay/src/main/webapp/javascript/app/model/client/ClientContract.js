/**
 * Client - Client Contract model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientContract', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'coontractName'
			},
			{
				name : 'contractType'
			},
			{
				name : 'clientId'
			},
			{
				name : 'contractId'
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