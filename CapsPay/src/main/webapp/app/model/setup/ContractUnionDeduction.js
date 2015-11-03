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
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'deductionTypeId',
				type : 'int'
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
				name : 'isBillableDeduction',
				type : 'int'
			},
			{
				name : 'isReducePensionableWages',
				type : 'int'
			},
			{
				name : 'isExcludeVacationPay',
				type : 'int'
			},
			{
				name : 'isExcludeHolidayPay',
				type : 'int'
			},
			{
				name : 'calculateBy',
				type : 'string'
			},
			{
				name : 'calculateOn',
				type : 'string'
			},
			{
				name : 'calculateRate',
				type : 'float'
			},
			{
				name : 'payCycle',
				type : 'string'
			},
			{
				name : 'capLifetimeAmount',
				type : 'float'
			},
			{
				name : 'capYtdAmount',
				type : 'float'
			},
			{
				name : 'capWorkPeriodAmount',
				type : 'float'
			},
			{
				name : 'capMonthAmount',
				type : 'float'
			},
			{
				name : 'capCheckAmount',
				type : 'float'
			},
			{
				name : 'prVendorId',
				type : 'int'
			},
			{
				name : 'bankAccount',
				type : 'string'
			},
			{
				name : 'bankRoute',
				type : 'string'
			},
			{
				name : 'netCheckMinimum',
				type : 'float'
			},
			{
				name : 'inActiveReason',
				type : 'string'
			},
			{
				name : 'priority',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'capYtdCatchupAmount',
				type : 'float'
			},
			{
				name : 'zeroNet',
				type : 'int'
			},
			{
				name : 'employerMatchPercent',
				type : 'float'
			},
			{
				name : 'employerMatchAmount',
				type : 'float'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'amVendorNo',
				type : 'string'
			},
			{
				name : 'vendorName',
				type : 'string'
			},
			{
				name : 'vendorAddress',
				type : 'string'
			},
			{
				name : 'vendorCity',
				type : 'string'
			},
			{
				name : 'vendorState',
				type : 'string'
			},
			{
				name : 'vendorZip',
				type : 'string'
			},
			{
				name : 'vendorCountry',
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
				name : 'userId',
				type : 'string'
			},
			{
				name : 'createDatetime',
				type : 'date'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDateTime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});