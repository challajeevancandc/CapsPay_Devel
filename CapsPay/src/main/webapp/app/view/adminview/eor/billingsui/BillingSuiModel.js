/**
 * Eor - Billing SUI detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.billingsui.BillingSuiModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-billingsui-viewmodel',
	requires : ['CapsPay.model.eor.BillingSui'],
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
		yearComboList : {
			// model : 'CapsPay.model.eor.BillingSui',
			/*
			 * fields : [ {name: 'year',type : 'int'} , {name: 'deleted',type : 'int'} ],
			 */
			model : 'CapsPay.model.eor.BillingSui',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'billingSuiController/getYearBillingSuiComboList',
				reader : {
					type : 'array'
				}
			}
		}
	}

});