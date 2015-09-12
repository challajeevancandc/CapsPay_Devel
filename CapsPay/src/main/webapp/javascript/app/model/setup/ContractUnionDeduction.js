/**
 * setup contract-union-deduction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionDeduction', {
	extend : 'Ext.data.Model',
	idProperty : 'contractUnionDeductionId',
	fields : [
			{
				name : 'contractUnionDeductionId',
				type : 'int'
			},
			{
				name : 'priority',
				type : 'int'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'effectiveDate',
				type : 'date'
			},
			{
				name : 'deductionType',
				type : 'string'
			},
			{
				name : 'rate',
				type : 'float'
			},
			{
				name : 'ytdLimit',
				type : 'float'
			},
			{
				name : 'active',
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
			} ]

});