/**
 * setup contract union benefit group model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionBenefit', {
	extend : 'Ext.data.Model',
	idProperty : 'contractUnionBenefitId',
	fields : [
			{
				name : 'contractUnionBenefitId',
				type : 'int'
			},
			{
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'benefitGroupId',
				type : 'int'
			},
			{
				name : 'benefitGroup',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'effectiveDate',
				type : 'string'
				/*convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'unionCode',
				type : 'string'
			},
			{
				name : 'rateGroup',
				type : 'string'
			},
			{
				name : 'productionCode',
				type : 'string'
			},
			{
				name : 'deleted',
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
				name : 'createDatetime',
				type : 'date'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]
});