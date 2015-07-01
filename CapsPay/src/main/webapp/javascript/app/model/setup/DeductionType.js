/**
 * Admin's setup - Deduction Type model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.DeductionType', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'deductionType'
			},
			{
				name : 'description'
			},
			{
				name : 'deductionClass'
			},
			{
				name : 'shortDescription'
			},
			{
				name : 'capWorkPeriodAmt'
			},
			{
				name : 'calcRate'
			},
			{
				name : 'calcOn'
			},
			{
				name : 'calcBy'
			},
			{
				name : 'payableAccount'
			},
			{
				name : 'idDeductionClass'
			},
			{
				name : 'capLifetimeAmt'
			},
			{
				name : 'capYtdAmt'
			},
			{
				name : 'capMonthAmt'
			},
			{
				name : 'capCheckAmt'
			},
			{
				name : 'isUnionDeduction'
			},
			{
				name : 'isBillableDeduction'
			},
			{
				name : 'isAllowForBatch'
			},
			{
				name : 'isAllowForTc'
			},
			{
				name : 'isDGAEPension'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateCount'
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