/**
 * this view/class is used to provide common functionality to any form like save,clear,delete,duplicate
 * just use xtype in page where you want to use this.it is also customizable  form
 * @author kshahu
 */

Ext.define('CapsPay.view.common.CustomForm', {
	extend : 'Ext.form.Panel',
	requires : [ 'Ext.form.Panel', 'Ext.button.Button',
			'CapsPay.view.common.CustomTextArea',
			'CapsPay.view.common.CustomTextField' ],
	xtype : 'customform',
	/*buttons in toolbar*/
	isClearBtn : true,
	isSaveBtn : true,
	isDeleteBtn : true,
	isRefreshBtn : true,
	isDuplicateBtn : false,
	isCopyBtn : false,
	isResetPassword : false,
	isExportBtn : false,
	isImportBtn : false,
	isAddGrp1 : false,
	isAddGrp2 : false,
	isAddGrp3 : false,
	isCopyPrevYear : false,
	isCopyContractBtn : false,
	isClientEmpBtn : false,
	isEOREmpBtn : false,
	isAddAllLocationsBtn : false,
	isResetDefaultBtn : false,
	parentContainerOfToolBar : null,
	initComponent : function() {
		var me = this;
		var tbarItems = [];
		if (me.isClearBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Clear',
				handler : 'onClearBtnClick'
			});
		}
		if (me.isSaveBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Save',
				iconCls : 'save-icon',
				handler : 'onSaveBtnClick'
			});
		}
		if (me.isCopyPrevYear) {
			tbarItems.push({
				xtype : 'button',
				text : 'Copy prev year',
				handler : 'onCopyPrevYearBtnClick'
			});
		}
		if (me.isAddGrp1) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 1',
				handler : 'onAddGrp1BtnClick'
			});
		}
		if (me.isAddGrp2) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 2',
				handler : 'onAddGrp2BtnClick'
			});
		}
		if (me.isAddGrp3) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 3',
				handler : 'onAddGrp3BtnClick'
			});
		}
		if (me.isDeleteBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Delete',
				iconCls : 'delete-icon',
				disabled : true,
				handler : 'onDeleteBtnClick'
			});
		}
		if (me.isResetPassword) {
			tbarItems.push({
				xtype : 'button',
				text : 'Reset Password',
				handler : 'onResetPasswordBtnClick'
			});
		}
		if (me.isDuplicateBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Duplicate',
				disabled : true,
				//iconCls:'save-icon',
				handler : 'onDuplicateBtnClick'
			});
		}
		if (me.isCopyBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Copy',
				disabled : true,
				handler : 'onCopyBtnClick'
			});
		}
		if (me.isRefreshBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Refresh',
				iconCls : 'refresh-icon',
				handler : 'onRefreshBtnClick'
			});
		}
		if (me.isCopyContractBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Copy Contracts',
				handler : 'onToolBarCopyContractBtnClick'
			});
		}
		if (me.isExportBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Export',
				handler : 'onExportBtnClick'
			});
		}
		if (me.isImportBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Import',
				handler : 'onImportBtnClick'
			});
		}
		if (me.isClientEmpBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Client-Emp',
				handler : 'onClientEmpBtnClick'
			});
		}
		if (me.isEOREmpBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'EOR-Emp',
				handler : 'onEOREmpBtnClick'
			});
		}
		if (me.isAddAllLocationsBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add All Locations',
				handler : 'onAddAllLocationsBtnClick'
			});
		}
		if (me.isResetDefaultBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Reset to Default',
				handler : 'onResetDefaultBtnClick'
			});
		}
		me.dockedItems = [ {
			xtype : 'toolbar',
			dock : 'top',
			parentContainerOfToolBar : me.xtype,//this line is used to find the parent conatianer of toolbar like formpanel to submit the form
			items : tbarItems
		} ];

		me.callParent();

	}

});