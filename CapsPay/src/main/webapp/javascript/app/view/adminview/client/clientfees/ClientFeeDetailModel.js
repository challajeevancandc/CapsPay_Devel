/**
 * Client - Client Fee detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFeeDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientfeedetail-viewmodel',
	requires : [ 'CapsPay.model.client.ClientFee',
			'CapsPay.model.setup.FeeType' ],
	stores : {
		clientFeeList : {
			model : 'CapsPay.model.client.ClientFee',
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
		feeTypeList : {
			model : 'CapsPay.model.setup.FeeType',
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