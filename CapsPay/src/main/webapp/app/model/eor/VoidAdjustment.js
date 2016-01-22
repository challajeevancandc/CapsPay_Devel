/**
 * Main->Eor- Void/Adjustment model
 * 
 * @author apuppala
 */
Ext.define('CapsPay.model.eor.VoidAdjustment', {
	extend : 'Ext.data.Model',
	fields : [
			
			{
				name : 'checkNumbersMinimum',
				type : 'int'
			},
			{
				name : 'checkNumbersMaximum',
				type : 'int'
			},
			{
				name : 'checkNumbers',
				type : 'int'/*,
				renderer : function(v, record) {
					debugger;
					var val = record.get('checkNumbersMinimum') + '';
					if ((record.get('checkNumbersMaximum') != 0)
							&& (record.get('checkNumbersMaximum') != record.get('checkNumbersMinimum'))) {
						val = val + ' - ' + record.get('checkNumbersMaximum'); 
					}
					return val;
				}*/
			},
			{
				name : 'ssn',
				type : 'string'
			},
			{
				name : 'firstName',
				type : 'string'
			},
			{
				name : 'lastName',
				type : 'string'
			},
			{
				name : 'bankName',
				type : 'string',
				convert: function( v, record ) {
				       return record.get( 'bankName' ) + ' ' + record.get( 'bankNumber' );
				    }
			},
			{
				name : 'employeeName',
				type : 'string',
				convert: function( v, record ) {
				       return record.get( 'firstName' ) + ' ' + record.get( 'lastName' );
				    }
			},
			{
				name : 'payDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.payDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'projectName',
				type : 'string'
			},
			{
				name : 'batchId',
				type : 'int'
			},
			{
				name : 'batchType',
				type : 'string'
			},
			{
				name : 'paymentType',
				type : 'string'
			},
			{
				name : 'paymentStatus',
				type : 'string'
			},
			{
				name : 'eorStatus',
				type : 'string'
			},
			{
				name : 'paymentAmount',
				type : 'float'
			}
			 ]
});