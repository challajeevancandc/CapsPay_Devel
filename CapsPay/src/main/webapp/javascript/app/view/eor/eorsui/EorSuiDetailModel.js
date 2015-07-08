/**
 * Eor - Eor SUI detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.eor.eorsui.EorSuiDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-suidetail-viewmodel',
	requires : [ 'CapsPay.model.eor.EorSui' ],
	stores : {
		eorSuiList : {
			model : 'CapsPay.model.eor.EorSui',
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