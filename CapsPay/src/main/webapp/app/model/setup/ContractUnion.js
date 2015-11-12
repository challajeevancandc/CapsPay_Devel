/**
 * setup contract-union model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnion', {
	extend : 'Ext.data.Model',
	idProperty : 'contractUnionId',
	fields : [
			{
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'unionId',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'parentUnion',
				type : 'string'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'unionLocalId',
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
				name : 'userId',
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
			} ]

});