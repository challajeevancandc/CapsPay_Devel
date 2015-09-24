/**
 * setup contracts model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractHireLocation', {
	extend : 'Ext.data.Model',
	idProperty : 'contractHireLocationId',
	fields : [
			{
				name : 'contractHireLocationId',
				type : 'int'
			},
			{
				name : 'hireLocationCode',
				type : 'string'
			},
			{
				name : 'hireLocationName',
				type : 'string'
			},
			{
				name : 'hireLocationId',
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}]

});