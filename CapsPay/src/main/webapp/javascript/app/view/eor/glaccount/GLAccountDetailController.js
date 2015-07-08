/**
 * Admin's eor - GL Account detail view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.eor.glaccount.GLAccountDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-glaccountdetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
