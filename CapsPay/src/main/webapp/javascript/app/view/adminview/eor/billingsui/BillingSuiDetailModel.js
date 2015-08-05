/**
 * Eor - Billing SUI detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.billingsui.BillingSuiDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-billingsuidetail-viewmodel',
	requires : [ 'CapsPay.model.eor.BillingSui' ],
	stores : {
		billingSuiList : {
			model : 'CapsPay.model.eor.BillingSui',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'billingSuiController/getBillingSuiList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		yearList : {
			model : 'CapsPay.model.eor.BillingSui',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'billingSuiController/getYearBillingSuiComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});