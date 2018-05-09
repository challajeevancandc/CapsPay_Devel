/**
 * System's Non-Symmetry Tax model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.NonSymmetryTax', {
	extend : 'Ext.data.Model',
	idProperty : 'nonSymmetryTaxId',
	fields : [
			{
				name : 'nonSymmetryTaxId',
				type : 'int'
			},
			{
				name : 'taxTypeId',
				type : 'int'
			},
			{
				name : 'currentTaxTypeId',
				type : 'int'
			},
			{
				name : 'taxType',
				type : 'string'
			},
			{
				name : 'taxTypeDescription',
				type : 'string'
			},
			{
				name : 'taxTypeToReplaceId',
				type : 'int'
			},
			{
				name : 'currentTaxTypeToReplaceId',
				type : 'int'
			},
			{
				name : 'replaceTaxType',
				type : 'string'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'corpCode',
				type : 'string'
			},
			{
				name : 'isAllEmployeeTypesExceptCorporation',
				type : 'int'
			},
			{
				name : 'isHeadTax',
				type : 'int'
			},
			{
				name : 'isAllowEOROptOut',
				type : 'int'
			},
			{
				name : 'employeeTypeId',
				type : 'int'
			},
			{
				name : 'employeeType',
				type : 'string'
			},
			{
				name : 'employeeTypeDescription',
				type : 'string'
			},
			{
				name : 'effectiveDate',
				type : 'string'
			},
			{
				name : 'calculateOn',
				type : 'string'
			},
			{
				name : 'calculateBy',
				type : 'string'
			},
			{
				name : 'isFlat',
				type : 'int'
			},
			{
				name : 'isEorTax',
				type : 'int'
			},
			{
				name : 'isBillingTax',
				type : 'int'
			},
			{
				name : 'isExcludeClient',
				type : 'int'
			},
			{
				name : 'taxRate',
				type : 'float'
			},
			{
				name : 'wageMinimumDay',
				type : 'float'
			},
			{
				name : 'wageMinimumWeek',
				type : 'float'
			},
			{
				name : 'wageMinimumByWeekly',
				type : 'float'
			},
			{
				name : 'wageMinimumSemiMonthly',
				type : 'float'
			},
			{
				name : 'wageMinimumMonthly',
				type : 'float'
			},
			{
				name : 'wageMinimumQuarterly',
				type : 'float'
			},
			{
				name : 'wageMinimumSemiAnnual',
				type : 'float'
			},
			{
				name : 'wageMinimumAnnual',
				type : 'float'
			},
			{
				name : 'wageBaseDay',
				type : 'float'
			},
			{
				name : 'wageBaseWeek',
				type : 'float'
			},
			{
				name : 'wageBaseByWeekly',
				type : 'float'
			},
			{
				name : 'wageBaseSemiMonthly',
				type : 'float'
			},
			{
				name : 'wageBaseMonthly',
				type : 'float'
			},
			{
				name : 'wageBaseQuarterly',
				type : 'float'
			},
			{
				name : 'wageBaseSemiAnnual',
				type : 'float'
			},
			{
				name : 'wageBaseAnnual',
				type : 'float'
			},
			{
				name : 'isBasedOnLocation',
				type : 'int'
			},
			{
				name : 'isCreditFWT',
				type : 'int'
			},
			{
				name : 'isReplaceOtherLocalTax',
				type : 'int'
			},
			{
				name : 'country',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'workersCompensationTypeCode',
				type : 'string'
			},
			{
				name : 'excludeWorkersCompensationTypeCode',
				type : 'string'
			},
			{
				name : 'isActive',
				type : 'int'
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
				name : 'isBasedOnWorkedHours',
				type : 'int'
			},
			{
				name : 'flatCapDaily',
				type : 'float'
			},
			{
				name : 'flatCapWeekly',
				type : 'float'
			},
			{
				name : 'flatCapBiWeekly',
				type : 'float'
			},
			{
				name : 'flatCapSemiMonthly',
				type : 'float'
			},
			{
				name : 'flatCapMonthly',
				type : 'float'
			},
			{
				name : 'flatCapQuarterly',
				type : 'float'
			},
			{
				name : 'flatCapSemiAnnual',
				type : 'float'
			},
			{
				name : 'flatCapAnnual',
				type : 'float'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});