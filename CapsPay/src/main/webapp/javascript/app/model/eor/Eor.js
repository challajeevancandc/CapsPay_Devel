/**
 * Eor model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.Eor', {
	extend : 'Ext.data.Model',
    idProperty : 'eorId',
	fields : [
			{
				name : 'eorId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'corpCode',
				type : 'string'
			},
			{
				name : 'corpName',
				type : 'string'
			},
			{
				name : 'masterTaxCode',
				type : 'string'
			},
			{
				name : 'dbaName',
				type : 'string'
			},
			{
				name : 'fedId',
				type : 'string'
			},
			{
				name : 'suiId',
				type : 'string'
			},
			{
				name : 'accountmateDb',
				type : 'string'
			},
			{
				name : 'address1',
				type : 'string'
			},
			{
				name : 'address2',
				type : 'string'
			},
			{
				name : 'city',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'country',
				type : 'string'
			},
			{
				name : 'lastInvoiceNum',
				type : 'int'
			},
			{
				name : 'maximumPaymentAmount',
				type : 'float'
			},
			{
				name : 'logoPath',
				type : 'string'
			},
			{
				name : 'exportDirectory',
				type : 'string'
			},
			{
				name : 'employerNumber',
				type : 'string'
			},
			{
				name : 'forceSUIRes',
				type : 'int'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'string'
			},
			{
				name : 'updateCount',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'string'
			} ]
});