/**
 * Eor - Bank Account detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.bankaccount.BankAccountDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-bankaccountdetail-viewmodel',
	requires : [ 'CapsPay.model.eor.BankAccount' ],
	stores : {
		bankAccountList : {
			model : 'CapsPay.model.eor.BankAccount',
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
		accountTypeList : {
			fields : [ {
				name : 'type'
			}, {
				name : 'name'
			} ],
			data : [ {
				type : 'C',
				name : 'CHECKING'
			}, {
				type : 'S',
				name : 'SAVINGS'
			} ]
		}
	}

});