/**
 * Eor - Tax Payment detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-taxpayment-viewmodel',
	requires : [ 'CapsPay.model.eor.TaxPayment' ],
	stores : {
		taxPaymentList : {
			model : 'CapsPay.model.eor.TaxPayment',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'taxPaymentController/getTaxPaymentList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		checkTypeList : {
			fields : [ {
				name : 'type'
			}, {
				name : 'name'
			} ],
			data : [ {
				type : 'C',
				name : 'AP Check'
			}, {
				type : 'E',
				name : 'EFT'
			} ]
		},
		taxYearList : {
			fields : [ {
				name : 'value'
			}, {
				name : 'name'
			} ],
			data : [ {
				value : '2013',
				name : '2013'
			}, {
				value : '2014',
				name : '2014'
			} ]
		}
	}

});