/**
 * Admin's setup - Contract Union Schedule Occupation model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionScheduleOccupationSearch', {
	extend : 'Ext.data.Model',
//	idProperty : 'contractUnionScheduleOccupationId',
	fields : [
//			{
//				name : 'contractUnionScheduleOccupationId',
//				type : 'int'
//			},
//			{
//				name : 'contractUnionScheduleId',
//				type : 'int'
//			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'occupationCode',
				type : 'string'
			},

			{
				name : 'contractName',
				type : 'string'
			} ]

});