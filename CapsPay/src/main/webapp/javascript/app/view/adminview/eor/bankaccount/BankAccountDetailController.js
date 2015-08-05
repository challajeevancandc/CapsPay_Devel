/**
 *Eor - Bank Account detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.bankaccount.BankAccountDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-bankaccountdetail-viewctrl'
});
