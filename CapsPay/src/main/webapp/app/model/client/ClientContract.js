/**
 * Client - Client Contract model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientContract', {
	extend : 'Ext.data.Model',
	idProperty : 'clientContractId',
	fields : [
			{
				name : 'clientContractId',
				type : 'int'
			},
			{
				name : 'contractName',
				type : 'string'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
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
			},{
				name : 'userId',
				type : 'string'
			} ]
});