/**
 * this view/class is used to provide common functionality to any form like
 * save,clear,delete,duplicate just use xtype in page where you want to use
 * this.it is also customizable form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.common.CustomForm', {
	extend : 'Ext.form.Panel',
	requires : [ 'Ext.form.Panel', 'Ext.button.Button',
			'CapsPay.view.common.CustomTextArea',
			'CapsPay.view.common.CustomTextField' ],
	xtype : 'customform',
	scrollable : true,
	plugins : 'responsive',
	fieldDefaults : {
		labelSeparator : '',
		selectOnFocus : true
	},
	/* buttons in toolbar */
	isClearBtn : true,
	isSaveBtn : true,
	isDeleteBtn : true,
	isRefreshBtn : true,
	isDuplicateBtn : false,
	isCopyBtn : false,
	isMoveBtn : false,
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
	isNotesBtn : false,
	isClearFilterBtn : true ,
	// variable is passed from custom form declaration
	// is used to show toolbar button or not
	permissionType : '',
	// parentContainerOfToolBar : null,
	initComponent : function() {
		// checking permisstion to show  buttons
		var me = this;
		var isPermitable = Permission.isUserAuthorized(me.permissionType, null);
		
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
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				iconCls : 'save-icon',
				handler : 'onSaveBtnClick'
			});
		}
		if (me.isCopyPrevYear) {
			tbarItems.push({
				xtype : 'button',
				text : 'Copy prev year',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onCopyPrevYearBtnClick'
			});
		}
		if (me.isAddGrp1) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 1',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onAddGrp1BtnClick'
			});
		}
		if (me.isAddGrp2) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 2',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onAddGrp2BtnClick'
			});
		}
		if (me.isAddGrp3) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 3',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onAddGrp3BtnClick'
			});
		}
		if (me.isDeleteBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Delete',
				iconCls : 'delete-icon',
				disabled : true,
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onDeleteBtnClick'
			});
		}
		if (me.isResetPassword) {
			tbarItems.push({
				xtype : 'button',
				text : 'Reset Password',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onResetPasswordBtnClick'
			});
		}
		if (me.isDuplicateBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Duplicate',
				disabled : true,
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onDuplicateBtnClick'
			});
		}
		
		if (me.isMoveBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Move',
				disabled : true,
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onMoveBtnClick'
			});
		}
		
		if (me.isCopyBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Copy',
				disabled : true,
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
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
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onToolBarCopyContractBtnClick'
			});
		}
		if (me.isExportBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Export',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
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
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onClientEmpBtnClick'
			});
		}
		if (me.isEOREmpBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'EOR-Emp',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onEOREmpBtnClick'
			});
		}
		if (me.isAddAllLocationsBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add All Locations',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onAddAllLocationsBtnClick'
			});
		}
		if (me.isResetDefaultBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Reset to Default',
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onResetDefaultBtnClick'
			});
		}
		if (me.isNotesBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Notes',
				iconCls : 'note-icon',
				disabled : true,
				hidden : !isPermitable,//!Permission.isUserAuthorized(me.permissionType, null),
				handler : 'onNotesBtnClick'
			});
		}
		if (me.isClearFilterBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Clear Filter',
				iconCls : 'clearFilter-icon',
				iconAlign : 'left',
				scale : 'small',
				disabled : true,
				handler : 'onClearFilterBtnClick'
			});
		}
		me.dockedItems = [ {
			xtype : 'toolbar',
			dock : 'top',
			enableOverflow : true,
			items : tbarItems
		} ];

		me.callParent();

	}

});