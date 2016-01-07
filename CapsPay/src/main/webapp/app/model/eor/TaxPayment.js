/**
 * Eor-Tax Payment model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.TaxPayment', {
	extend : 'Ext.data.Model',
	idProperty : 'taxTypeId',
	fields : [
			/*{
				name : 'taxPaymentId',
				defaultValue : 0,
				type : 'int'
			},*/
			{
				name : 'taxTypeId',
				type : 'int'
			},
			{
				name : 'bankId',
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'taxType',
				type : 'string'
			},
			{
				name : 'masterTaxCode',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'fromPayYearMonth',
				type : 'string'
			},
			{
				name : 'toPayYearMonth',
				type : 'string'
			},
			{
				name : 'calculatedOn',
				type : 'float'
			},
			{
				name : 'taxWithheld',
				type : 'float'
			},
			{
				name : 'taxPaid',
				type : 'float'
			},
			{
				name : 'taxDue',
				type : 'float'
			},
			
			
			{
				name : 'paymentComment',
				type : 'string'
			},
			{
				name : 'sendToGl',
				type : 'int'
			},
			{
				name : 'sentToGl',
				type : 'int'
			},
			{
				name : 'taxYearMonth',
				type : 'int'
			},
			{
				name : 'paymentYearMonth',
				type : 'int'
			},
			{
				name : 'checkType',
				type : 'string'
			},
			{
				name : 'checkNumber',
				type : 'string'

			},
			{
				name : 'settlementDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateFormat());
				}

			},
			{
				name : 'liabilityDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateFormat());
				}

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
				name : 'createDatetime',
				type : 'date'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});