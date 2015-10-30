/**
 * Admin's common - TaxType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.common.TaxType', {
	extend : 'Ext.data.Model',
	idProperty : 'taxTypeId',
	fields : [
			{
				name : 'taxTypeId',
				type : 'int'
			},
			{
				name : 'taxType',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'symmetryId',
				type : 'int'
			},
			{
				name : 'overHeadType',
				type : 'string'
			},
			{
				name : 'costCodeOverheadType',
				type : 'string'
			},
			{
				name : 'uploadFilesOverheadType',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'isEmployer',
				type : 'int'
			},
			{
				name : 'isFederal',
				type : 'int'
			},
			{
				name : 'isState',
				type : 'int'
			},
			{
				name : 'isLocal',
				type : 'int'
			},
			{
				name : 'isSymmetry',
				type : 'int'
			},
			{
				name : 'isRateAvailable',
				type : 'int'
			},
			{
				name : 'excludeBilling',
				type : 'int'
			},
			{
				name : 'excludeEor',
				type : 'int'
			},
			{
				name : 'sortOrder',
				type : 'int'
			},
			{
				name : 'revenueGlAccount',
				type : 'string'
			},
			{
				name : 'expenseGlAccount',
				type : 'string'
			},
			{
				name : 'liaGlAccount',
				type : 'string'
			},
			{
				name : 'masterTaxCode',
				type : 'string'
			},
			{
				name : 'wageBaseType',
				type : 'string'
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
					return Ext.util.Format.date(new Date(record.data.updateDateTime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});