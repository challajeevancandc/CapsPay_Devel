/**
 * Admin's setup - Contract Union Schedule Occupation model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionScheduleOccupation', {
	extend : 'Ext.data.Model',
	idProperty : 'contractUnionScheduleOccupationId',
	fields : [
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleId',
				type : 'int'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'occupationCode',
				type : 'string'
			},
			{
				name : 'guaranteeDays',
				type : 'int'
			},
			{
				name : 'guaranteeHours',
				type : 'float'
			},
			{
				name : 'distantGuaranteeHours',
				type : 'float'
			},
			{
				name : 'distantGuaranteeDays',
				type : 'int'
			},
			{
				name : 'amOccCode',
				type : 'string'
			},
			{
				name : 'isCalcProdFee',
				type : 'int'
			},
			{
				name : 'isAllowedForCorp',
				type : 'int'
			},
			{
				name : 'isExecutive',
				type : 'int'
			},
			{
				name : 'isNyMtf',
				type : 'int'
			},
			{
				name : 'workersCompensationTypeCode',
				type : 'string'
			},
			{
				name : 'workersCompensationFeeOverride',
				type : 'string'
			},
			{
				name : 'unionOccupationCode',
				type : 'string'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'isTalent',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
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