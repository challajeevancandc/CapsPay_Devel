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
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'taxTypeId',
				type : 'int'
			},
			{
				name : 'taxType',
				type : 'string'
			},
			{
				name : 'taxTypeToReplaceId',
				type : 'int'
			},
			{
				name : 'replaceTaxType',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'isReplaceOtherLocalTax',
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'eor',
				type : 'string'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'isAllEmployeeTypesExceptCorps',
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
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}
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
				name : 'wageMinD',
				type : 'float'
			},
			{
				name : 'wageMinW',
				type : 'float'
			},
			{
				name : 'wageMinBw',
				type : 'float'
			},
			{
				name : 'wageMinSm',
				type : 'float'
			},
			{
				name : 'wageMinM',
				type : 'float'
			},
			{
				name : 'wageMinQ',
				type : 'float'
			},
			{
				name : 'wageMinSa',
				type : 'float'
			},
			{
				name : 'wageMinA',
				type : 'float'
			},
			{
				name : 'wageBaseD',
				type : 'float'
			},
			{
				name : 'wageBaseW',
				type : 'float'
			},
			{
				name : 'wageBaseBw',
				type : 'float'
			},
			{
				name : 'wageBaseSm',
				type : 'float'
			},
			{
				name : 'wageBaseM',
				type : 'float'
			},
			{
				name : 'wageBaseQ',
				type : 'float'
			},
			{
				name : 'wageBaseSa',
				type : 'float'
			},
			{
				name : 'wageBaseA',
				type : 'float'
			},
			{
				name : 'isBasedOnLocation',
				type : 'int'
			},
			{
				name : 'isCreditFwt',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}
	]

});