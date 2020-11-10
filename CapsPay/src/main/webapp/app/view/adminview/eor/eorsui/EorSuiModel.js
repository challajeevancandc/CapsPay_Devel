/**
 * Eor - Eor SUI detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eorsui.EorSuiModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-sui-viewmodel',
	requires : ['CapsPay.model.eor.EorSui'],
	stores : {
		eorSuiList : {
			model : 'CapsPay.model.eor.EorSui',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'eorSUIController/getEorSUIList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		yearComboList : {
			fields : [{
				name : 'year',
				type : 'int'
			}],
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorSUIController/getYearComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});