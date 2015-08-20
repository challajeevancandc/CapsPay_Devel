/**
 * Admin's setup - Deduction Type model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.DeductionType', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idDeductionClass'
			},
			{
				name : 'deductionClass',
				type : 'string'
			},
			{
				name : 'deductionType',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'shortDescription',
				type : 'string'
			},
			{
				name : 'capWorkPeriodAmt',
				type : 'float'
			},
			{
				name : 'calcRate',
				type : 'float'
			},
			{
				name : 'calcOn',
				type : 'string'
			},
			{
				name : 'calcBy',
				type : 'string'
			},
			{
				name : 'payableAccount',
				type : 'string'
			},
			{
				name : 'capLifetimeAmt',
				type : 'float'
			},
			{
				name : 'capYtdAmt',
				type : 'float'
			},
			{
				name : 'capMonthAmt',
				type : 'float'
			},
			{
				name : 'capCheckAmt',
				type : 'float'
			},
			{
				name : 'isUnionDeduction',
				type : 'int'
			},
			{
				name : 'isBillableDeduction',
				type : 'int'
			},
			{
				name : 'isAllowForBatch',
				type : 'int'
			},
			{
				name : 'isAllowForTc',
				type : 'int'
			},
			{
				name : 'isDGAEPension',
				type : 'int'
			},
			{
				name : 'deleted',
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
				name : 'createDatetime',
				type : 'date'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});