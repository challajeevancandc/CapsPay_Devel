/**
 * this view/class is used to provide common functionality to any form like save,clear,delete,duplicate just use xtype in page where you want to use this.it is also customizable form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.common.CustomForm', {
	extend : 'Ext.form.Panel',
	requires : ['Ext.form.Panel', 'Ext.button.Button', 'CapsPay.view.common.CustomTextArea', 'CapsPay.view.common.CustomTextField'],
	xtype : 'customform',
	scrollable : true,
	plugins : 'responsive',
	fieldDefaults : {
		labelSeparator : '',
		selectOnFocus : true
	},
	bodyBorder : true,
	/* buttons in toolbar */
	isClearBtn : true,
	isSaveBtn : true,
	isDeleteBtn : true,
	isTurnOffPMLogon : false,
	isRefreshBtn : true,
	isDuplicateBtn : false,
	isCopyBtn : false,
	isMoveBtn : false,
	isResetPwrd : false,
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
	isClearFilterBtn : false,
	isDownloadTemplateBtn : false,
	isShowMostRecent : false,
	isProjectEmployeeSaveBtn : false,
	// variable is passed from custom form declaration
	// is used to show toolbar button or not
	permissionType : '',
	//Used to add securable for toolbar buttons
	permissionTypeForButtons : '',
	isShiftsWindow : false,
	isShowAllEmployees : false,
	initComponent : function() {
		// checking permisstion to show buttons
		var me = this;
		var isPermitable = Permission.isUserAuthorized(me.permissionType, null);
		var isPermitableForButton = Permission.isUserAuthorized(me.permissionTypeForButtons, null);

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
				hidden : !isPermitable,
				iconCls : 'save-icon',
				handler : 'onSaveValidateForm'
			});
		}
		if (me.isCopyPrevYear) {
			tbarItems.push({
				xtype : 'button',
				text : 'Copy prev year',
				hidden : !isPermitable,
				handler : 'onCopyPrevYearBtnClick'
			});
		}
		if (me.isAddGrp1) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 1',
				hidden : !isPermitable,
				handler : 'onAddGrp1BtnClick'
			});
		}
		if (me.isAddGrp2) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 2',
				hidden : !isPermitable,
				handler : 'onAddGrp2BtnClick'
			});
		}
		if (me.isAddGrp3) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add Grp 3',
				hidden : !isPermitable,
				handler : 'onAddGrp3BtnClick'
			});
		}
		if (me.isDeleteBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Delete',
				iconCls : 'delete-icon color-red small-btn-font-size',
				disabled : true,
				hidden : !isPermitable,
				handler : 'onDeleteBtnClick'
			});
		}
		if (me.isTurnOffPMLogon) {
			tbarItems.push({
				xtype : 'button',
				text : 'Turn Off PM Logon',
				// iconCls : 'delete-icon',
				disabled : true,
				hidden : !isPermitable,
				handler : 'onTurnOffPMLogonBtnClick'
			});
		}
		if (me.isResetPwrd) {
			tbarItems.push({
				xtype : 'button',
				text : 'Reset Password',
				hidden : !isPermitable,
				handler : 'onResetPasswordBtnClick'
			});
		}
		if (me.isDuplicateBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Duplicate',
				disabled : true,
				hidden : !isPermitable,
				handler : 'onDuplicateBtnClick'
			});
		}

		if (me.isMoveBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Move',
				disabled : true,
				hidden : !isPermitable,
				handler : 'onMoveBtnClick'
			});
		}

		if (me.isCopyBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Copy',
				disabled : true,
				hidden : !isPermitable,
				handler : 'onCopyBtnClick'
			});
		}

		if (me.isResetDefaultBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Reset to Default',
				hidden : !isPermitable,
				handler : 'onResetDefaultBtnClick'
			});
		}

		if (me.isRefreshBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Refresh',
				iconCls : 'x-fa fa-refresh color-green small-btn-font-size',
				handler : 'onRefreshBtnClick'
			});
		}
		if (me.isCopyContractBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Copy Contracts',
				hidden : !isPermitable,
				handler : 'onToolBarCopyContractBtnClick'
			});
		}
		if (me.isExportBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Export',
				hidden : !isPermitable,
				handler : 'onExportBtnClick'
			});
		}
		if (me.isImportBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Import',
				hidden : !isPermitable,
				handler : 'onImportBtnClick'
			});
		}
		if (me.isClientEmpBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Client-Emp',
				hidden : !isPermitable,
				handler : 'onClientEmpBtnClick'
			});
		}
		if (me.isEOREmpBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'EOR-Emp',
				hidden : !isPermitable,
				handler : 'onEOREmpBtnClick'
			});
		}
		if (me.isAddAllLocationsBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add All Locations',
				hidden : !isPermitableForButton,
				handler : 'onAddAllLocationsBtnClick'
			});
		}

		if (me.isNotesBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Notes',
				iconCls : 'note-icon', //'x-fa fa-sticky-note-o',
				disabled : true,
				hidden : !isPermitable,
				handler : 'onNotesBtnClick'
			});
		}
		if (me.isClearFilterBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Clear Filter',
				iconCls : 'clearFilter-icon', //x-fa fa-filter
				iconAlign : 'left',
				scale : 'small',
				disabled : true,
				handler : 'onClearFilterBtnClick'
			});
		}
		if (me.isDownloadTemplateBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Download Template',
				hidden : !isPermitable,
				handler : 'onDownloadTemplateBtnClick'
			});
		}
		if (me.isShowMostRecent) {
			tbarItems.push({
				xtype: 'button',
				text: 'Show Most Recent',
				hidden: !isPermitable,
				handler: 'onShowMostRecent',
				reference: 'showMostRecent'
			});
		}
		if (me.isProjectEmployeeSaveBtn) {
			tbarItems.push({
				xtype : 'button',
				text : 'Add-To-Batch',
				hidden : !isPermitable,
				iconCls : 'save-icon',
				reference : 'addToBatchBtn',
				handler : 'onSaveValidateForm'
			});
		}
		if(me.isShiftsWindow){
			tbarItems.push({
				xtype : 'button',
				text : 'Configure shifts',
				handler : 'onAddShiftBtnClick',
				reference : 'addShiftBtn',
				disabled : true
			});
		}if(me.isShowAllEmployees){
			tbarItems.push({
				xtype : 'checkbox',
				text : 'Show All Employees',
				handler : 'onShowAllEmployeesBtnClick',
				fieldLabel : 'Show All Employees',
				reference : 'showAllEmployeescheckbox',
				labelAlign : 'right',
				disabled : false,
				maxWidth : 130,
				labelWidth : 110
			});
		}
		me.dockedItems = [{
			xtype : 'toolbar',
			dock : 'top',
            hidden : tbarItems.length == 0 ? true : false,
			items : tbarItems
		}];

		me.callParent();

	}

});