/**
 * setup contracts model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractWorkLocation', {
	extend : 'Ext.data.Model',
	idProperty : 'contractWorkLocationId',
	fields : [
			{
				name : 'contractWorkLocationId',
				type : 'int'
			},
			{
				name : 'locationCode',
				type : 'string'
			},
			{
				name : 'locationName',
				type : 'string'
			},
			{
				name : 'locationId',
				type : 'int'
			},
			{
				name : 'contractId',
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
			}, ]

});