/**
 * System's Non-Symmetry Tax model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.NonSymmetryTax', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idTaxType',
				type : 'int'
			},
			{
				name : 'idTaxTypeToReplace',
				type : 'int'
			},
			{
				name : 'idEor',
				type : 'int'
			},
			{
				name : 'idClient',
				type : 'int'
			},
			{
				name : 'isAllEmployeeTypesExceptCorps',
				type : 'int'
			},
			{
				name : 'idemployeeType',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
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
				name : 'wcompTypeCode',
				type : 'string'
			},
			{
				name : 'excludeWcompTypeCode',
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}
	]

});