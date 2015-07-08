/**
 * Eor - Billing SUI detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.eor.billingsui.BillingSuiDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-billingsuidetail-viewmodel',
	requires : [ 'CapsPay.model.eor.BillingSui' ],
	stores : {
		billingSuiList : {
			model : 'CapsPay.model.eor.BillingSui',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		yearList : {
			// model : 'CapsPay.model.eor.EorSui',
			fields : [ {
				name : 'id'
			}, {
				name : 'value'
			} ],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});