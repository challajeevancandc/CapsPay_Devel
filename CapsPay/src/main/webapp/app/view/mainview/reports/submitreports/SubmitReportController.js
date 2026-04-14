Ext.define('CapsPay.view.mainview.reports.submitreports.SubmitReportController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.main-reports-submitreport-viewctrl',
	requires : ['CapsPay.model.reports.ReportParams'],
	isSucess : false,
	myMask : null,
	tempParamList : null,
	searchRangeCascade : null,
	submitReportAccessT : null,

	onSubmitReportDataRender : function() {
		var me = this;
		// populate submit report combo
		var reportComboStore = me.getStore('submitReportComboList');
		reportComboStore.load(function(records, operation, success) {
			if (success && records.length > 0 && !Permission.getIsMasterAdmin()) {
				for (var i = 0; i < records.length; i++) {
					reportSecurable = records[i].get('reportName').replace(" - ", "_");
					reportSecurable = reportSecurable.replace(/\s/g, "_");
					reportSecurable = 'Report_' + reportSecurable;
					var userSecurables = Permission.getUserSecurablesList();
					if (userSecurables != null || userSecurables != undefined) {
						for (var j = 0; j < userSecurables.length; j++) {
							if (reportSecurable == userSecurables[j].securableName && userSecurables[j].hasAccess == 0) {
								// remove from report combo list
								var rec = reportComboStore.findRecord('reportName', records[i].get('reportName'));
								reportComboStore.remove(rec);
							}
						}
					}
				}
			}
		});

	},
	onReportComboSelect : function(cmb, record, eOpts) {
		var me = this;
		// write code here after report combo select
		var submitReportForm = me.lookupReference('submitReportForm');
		submitReportForm.removeAll(true);
		// clearing all reference holder of child items of this
		// container
		submitReportForm.clearReferences();
		// get report params based upon report code
		me.getReportParams(record.get('reportCode'));
	},

	getReportParams : function(reportCode) {
		var me = this;
		// get the params list based upon report code
		var rptParamsStore = Helper.getStoreObject('submitReportController/getSubmitReportParams', 'CapsPay.model.reports.ReportParams', {
			'reportCode' : reportCode
		}, false);
		rptParamsStore.load(function(records, operation, success) {
			if (success) {
				var paramsList = records;
				me.tempParamList = records;
				me.buildReportParamsUI(paramsList);
			}
		});

	},

	buildReportParamsUI : function(paramsList) {
		var me = this;
		var selectedReport = me.lookupReference('cmbReportList').getSelection();
		var reportParamsFieldSet = me.lookupReference('submitReportForm');
		for (var i = 0; i < paramsList.length; i++ ) {
			var parameterType = paramsList[i].get('parameterType');
			var fields = null;
			switch (parameterType) {
				case 'LOOKUPRANGE':
				case 'LOOKUPRANGEV':
					if (paramsList[i].get('parameterName') == 'pClient') {
						fields = me.createClientRangeCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
					} else if (paramsList[i].get('parameterName') == 'pProject') {
						fields = me.createProjectRangeCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
					} else if (paramsList[i].get('parameterName') == 'pVendor') {
						fields = me.createVendorRangeCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
					}else if(paramsList[i].get('parameterName') == 'pWorkState' && paramsList[i].get('reportCode') == 'TJ_PRODTAX_STATE'){
                        fields = me.createCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
                    }else if(paramsList[i].get('parameterName') == 'pWorkState' && paramsList[i].get('reportCode') == 'TJ_PRODTAX_STATE_EXCEL'){
                        fields = me.createCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));  
					} else {
						fields = me.createRangeCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
					}

					break;
				/*
				 * case 'LOOKUPRANGEV': fields = this.createRangeCombo(paramsList[i],i); break;
				 * 
				 */
				case 'LOOKUPCOMBO':

					if (paramsList[i].get('parameterName') == 'pStatus' || paramsList[i].get('parameterName') == 'pSortBy') {
						fields = me.createStatusCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
					} else {
						fields = me.createCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
					}
					break;
				case 'DATERANGE':
					fields = me.createDateRange(paramsList[i], i, '', paramsList[i].get('parameterName'));
					break;
				case 'SEPARATOR':
					fields = {
						xtype : 'box',
						autoEl : {
							tag : 'hr'
						}
					};
					break;
				case 'LOOKUPRADIO':
					if (paramsList[i].get('parameterName') == 'pEmployeeTypeRB') {
						fields = me.createEmployeeTypeRadioGroup(paramsList[i], i);
					} else {
						fields = me.createRadioGroup(paramsList[i], i);
					}
					break;
				case 'GENERICTEXT':
					fields = me.createGenericTextField(paramsList[i], i);
					break;
				case 'SEARCHRANGE':
					if (paramsList[i].get('parameterName') == 'pSSN') {
						fields = me.createSSNTextFieldRange(paramsList[i], i, '', paramsList[i].get('parameterName'));
					} else if (paramsList[i].get('parameterName') == 'pLastName' || paramsList[i].get('parameterName') == 'pPayType' || paramsList[i].get('parameterName') == 'pPayPeriod') {
						fields = me.createTextFieldSearch(paramsList[i], i, '', paramsList[i].get('parameterName'));
					} else {
						fields = me.createTextFieldRange(paramsList[i], i, '', paramsList[i].get('parameterName'));
					}

					break;
				default:
					//console.log('REPORT PARAMETER NOT FOUND!');
					break;

			}
			if (fields != null)
				reportParamsFieldSet.add(fields);
		}
		// Adding report formats into field set
		var reportFormats = selectedReport.get('reportFormats');
		if (reportFormats != null && reportFormats != undefined && !Ext.isEmpty(reportFormats)) {
			var radioBtns = [];
			Ext.Array.each(reportFormats.split(','), function(value, index) {
				radioBtns.push({
					// xtype :'radio',
					name : 'rptFmt',
					margin : '0 0 0 20',
					boxLabel : value,
					inputValue : value
				});
			});
			var fieldSetReportFormats = Ext.create('Ext.form.FieldSet', {
				title : 'Report Format',
				autoHeight : true,
				autoDestroy : true,
				layout : 'hbox',
				items : [{
					xtype : 'radiogroup',
					reference : 'rdGrpReportFormat',
					items : radioBtns
				}]
			});

			// adding report formats to field set
			reportParamsFieldSet.add(fieldSetReportFormats);
			// setting default value of report format
			if (me.lookupReference('rdGrpReportFormat') && this.lookupReference('rdGrpReportFormat').items)
				me.lookupReference('rdGrpReportFormat').items.get(0).setValue(true);
		}
		// Adding Submit Button in fieldset
		var submitBtn = Ext.create('Ext.container.Container', {
			style : 'text-align:center',
			items : [{
				xtype : 'button',
				text : 'Submit Report',
				margin : '10 0',
				reference : 'btnSubmitReport',
				disabled : true,
				handler : 'onSubmitBtnClick'
			}]

		});
		reportParamsFieldSet.add(submitBtn);
		// perform sizing of child items
		me.getView().updateLayout();
		// this.lookupReference('formSubmitReport').doLayout();
		// build dependency
		me.buildDependencies();
	},

	createClientRangeCombo : function(record, i, defaultValues, name) {
		var me = this;

		var lookupRangeCmb = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			reference : record.get('parameterName'),
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : defaultValues == null ? false: true,
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				reference : 'cbRange' + i,
				itemId : 'cbRange' + i,
				listeners : {
					change : 'onLookupRangeComboCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					multiSelect : true,
					margin : '0 0 0 10',
					valueField : 'sourceReportValue',
					displayField : 'sourceDisplayValue',
					name : name + '_from',
					queryMode : 'local',
					// multiSelect : true,
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					store : me.populateStore(record),
					reference : 'fromRange' + i,
					listConfig : {
						minWidth : 430,
						getInnerTpl : function() {
							return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {sourceDisplayValue} </div>';
						}
					},
					listeners : {
						select : 'onClientComboSelect'
					}
				}]
			}]
		});
		if (defaultValues == null) {
			Ext.ComponentQuery.query('#cbRange' + i)[0].setValue(false);
		}
		return lookupRangeCmb;
	},

	onClientComboSelect : function() {
		var me = this;
		var clientId = null;
		var num = null;
		var num1 = null;
		var num2 = null;
		var num3 = null;
		for (var i = 0; i < me.tempParamList.length; i++ ) {
			var parameterName = me.tempParamList[i].get('parameterName');

			if (parameterName == 'pClient') {
				num = i;
			}
			if (parameterName == 'pProject') {
				num1 = i;
			}
			if (parameterName == 'pCPJob') {
				num2 = i;
			}
			if (parameterName == 'pJob') {
				num3 = i;
			}
		}

		clientId = me.lookupReference('fromRange' + num).getValue();
		var json = [];
		var selectedClients = "";
		for (var i = 0; i < clientId.length; i++ ) {
			if (clientId[i]) {
				if (selectedClients.length > 0)
					selectedClients += ',';
				selectedClients += "'" + clientId[i] + "'";
			}
		}
		/* Project store */
		if (num1 != null) {
			var projectStore = me.lookupReference('fromRange' + num1);
			projectStore.getStore().removeAll();
			projectStore.clearValue();
//			var projectStore = nFromRange;
			if (clientId != null) {
				projectStore.getStore().getProxy().setExtraParams({
					sourceTable : me.tempParamList[num1].get('sourceTable'),
					sourceDisplayValue : me.tempParamList[num1].get('sourceDisplayValue'),
					sourceReportValue : me.tempParamList[num1].get('sourceReportValue'),
					reportCode : me.tempParamList[num1].get('reportCode'),
					reportId : me.tempParamList[num1].get('reportId'),
					parameterId: me.tempParamList[num1].get('parameterId'),
					filter : me.tempParamList[num1].get('filter'),
					searchValue : selectedClients,
					eorId : Helper.getEorId()
				});
				projectStore.getStore().load();
			}
		}
		/* Client Prod Job Number store */
		if (num2 != null) {
			var cpjnStore = me.lookupReference('fromRange' + num2);
			cpjnStore.getStore().removeAll();
			cpjnStore.clearValue();
			if (clientId != null) {
				cpjnStore.getStore().getProxy().setExtraParams({
					sourceTable : me.tempParamList[num2].get('sourceTable'),
					sourceDisplayValue : me.tempParamList[num2].get('sourceDisplayValue'),
					sourceReportValue : me.tempParamList[num2].get('sourceReportValue'),
					reportCode : me.tempParamList[num2].get('reportCode'),
					reportId : me.tempParamList[num2].get('reportId'),
					parameterId: me.tempParamList[num2].get('parameterId'),
					filter : me.tempParamList[num2].get('filter'),
					searchValue : selectedClients,
					eorId : Helper.getEorId()
				});
				cpjnStore.getStore().load();
			}
		}
		/* Job Number store */
		if (num3 != null) {
			var jobNumberStore = me.lookupReference('fromRange' + num3);
			jobNumberStore.getStore().removeAll();
			jobNumberStore.clearValue();
			if (clientId != null) {
				jobNumberStore.getStore().getProxy().setExtraParams({
					sourceTable : me.tempParamList[num3].get('sourceTable'),
					sourceDisplayValue : me.tempParamList[num3].get('sourceDisplayValue'),
					sourceReportValue : me.tempParamList[num3].get('sourceReportValue'),
					reportCode : me.tempParamList[num3].get('reportCode'),
					reportId : me.tempParamList[num3].get('reportId'),
					parameterId: me.tempParamList[num3].get('parameterId'),
					filter : me.tempParamList[num3].get('filter'),
					searchValue : selectedClients,
					eorId : Helper.getEorId()
				});
				jobNumberStore.getStore().load();
			}
		}
		// return store;
	},

	createProjectRangeCombo : function(record, i, defaultValues, name) {
		var me = this;

		var lookupRangeCmb = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			reference : record.get('parameterName'),
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : defaultValues == null ? false: true,
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				reference : 'cbRange' + i,
				itemId : 'cbRange' + i,
				listeners : {
					change : 'onLookupRangeProjectComboCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					multiSelect : true,
					margin : '0 0 0 10',
					valueField : 'sourceReportValue',
					displayField : 'sourceDisplayValue',
					name : name + '_from',
					queryMode : 'local',
					// multiSelect : true,
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					store : me.projectComboList(record),
					reference : 'fromRange' + i,
					listConfig : {
						minWidth : 430,
						getInnerTpl : function() {
							return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {sourceDisplayValue} </div>';
						}
					}
				}]
			}]
		});
		if (defaultValues == null) {
			Ext.ComponentQuery.query('#cbRange' + i)[0].setValue(false);
		}
		return lookupRangeCmb;
	},
	
	createVendorRangeCombo : function(record, i, defaultValues, name) {
		var me = this;

		var lookupRangeCmb = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			reference : record.get('parameterName'),
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				reference : 'cbRange' + i,
				itemId : 'cbRange' + i,
				listeners : {
					change : 'onLookupRangeComboCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					multiSelect : true,
					margin : '0 0 0 10',
					valueField : 'sourceReportValue',
					displayField : 'sourceDisplayValue',
					name : name + '_from',
					queryMode : 'local',
					// multiSelect : true,
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					store : me.populateStore(record),
					reference : 'fromRange' + i,
					listConfig : {
						minWidth : 430,
						getInnerTpl : function() {
							return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {sourceDisplayValue} </div>';
						}
					},
					listeners : {
						specialkey : 'onVendorEnter'
					}
				}]
			}]
		});
		if (defaultValues == null) {
			Ext.ComponentQuery.query('#cbRange' + i)[0].setValue(false);
		}
		return lookupRangeCmb;
	},

	onVendorEnter : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.getVendorList();
		}
	},

	getVendorList : function() {
		var me = this;
		var num = null;
		for (var i = 0; i < me.tempParamList.length; i++ ) {
			var parameterName = me.tempParamList[i].get('parameterName');
			if (parameterName == 'pVendor') {
				num = i;
			}
		}
		if (num != null) {
			var fromRange = me.lookupReference('fromRange' + num);
			fromRange.getStore().removeAll();
			fromRange.getStore().getProxy().setExtraParams({
				sourceTable : me.tempParamList[num].get('sourceTable'),
				sourceDisplayValue : me.tempParamList[num].get('sourceDisplayValue'),
				sourceReportValue : me.tempParamList[num].get('sourceReportValue'),
				reportCode : me.tempParamList[num].get('reportCode'),
				filter : me.tempParamList[num].get('filter'),
				searchValue : fromRange.getRawValue(),
				eorId : Helper.getEorId()
			});
			fromRange.getStore().load();
			fromRange.getStore().clearFilter();
			fromRange.expand();
		}
	},

	createRangeCombo : function(record, i, defaultValues, name) {
		var me = this;

		var lookupRangeCmb = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			reference : record.get('parameterName'),
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : defaultValues == null ? false: true,
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				reference : 'cbRange' + i,
				itemId : 'cbRange' + i,
				listeners : {
					change : 'onLookupRangeComboCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					multiSelect : true,
					margin : '0 0 0 10',
					valueField : 'sourceReportValue',
					displayField : 'sourceDisplayValue',
					name : name + '_from',
					queryMode : 'local',
					// multiSelect : true,
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					store : me.populateStore(record),
					reference : 'fromRange' + i,
					listConfig : {
						minWidth : 430,
						getInnerTpl : function() {
							return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {sourceDisplayValue} </div>';
						}
					}
				}]
			}]
		});
		if (defaultValues == null) {
			Ext.ComponentQuery.query('#cbRange' + i)[0].setValue(false);
		}
		return lookupRangeCmb;
	},

	onChangeRangeCombo : function(cmb, field) {
		var me = this;
		var comboRef = cmb.getReference();
		var num = comboRef.replace('fromRange', '');
		var fromRange = me.lookupReference('fromRange' + num);
		var cbRange = me.lookupReference('cbRange' + num);
		if (fromRange.getValue().length != 0 && cbRange.getValue()) {
			me.lookupReference('btnSubmitReport').enable();
		} else {
			// me.lookupReference('btnSubmitReport').disable();
		}
	},

	onLookupRangeComboCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbRange', '');
			var fromRange = me.lookupReference('fromRange' + num);
			var toRange = 'toRange' + num;
			if (field.getValue()) {
				fromRange.enable();
				fromRange.focus();
				// me.lookupReference(toRange).enable();

				me.lookupReference('btnSubmitReport').enable();
			} else {
				if (fromRange.getValue()) {
					fromRange.reset();
					var paramNum = null;
					for (var i = 0; i < me.tempParamList.length; i++ ) {
						var parameterName = me.tempParamList[i].get('parameterName');

						if (parameterName == 'pClient') {
							paramNum = i;
						}
						if (paramNum == num) {
							var cbRange = me.lookupReference('cbRange' + i);
							if (parameterName == 'pProject') {
								if (cbRange.getValue() == 1) {
									cbRange.setValue(0);
								}
							} else if (parameterName == 'pCPJob') {
								if (cbRange.getValue() == 1) {
									cbRange.setValue(0);
								}
							}
						}
					}
				}
				/*
				 * if(me.lookupReference(toRange).getValue()) { me.lookupReference(toRange).setValue(''); }
				 */
				fromRange.disable();
				// me.lookupReference(toRange).disable();
				me.lookupReference('btnSubmitReport').disable();
				me.checkParamterIsEmpty();
			}
		}
	},

	onLookupRangeProjectComboCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbRange', '');
			var fromRange = me.lookupReference('fromRange' + num);
			var toRange = 'toRange' + num;
			var clientParam = null;
			var parameterPrompt = "";
			for (var i = 0; i < me.tempParamList.length; i++ ) {
				var parameterName = me.tempParamList[i].get('parameterName');				
				if (parameterName == 'pClient') {
					clientParam = i;
				} else if (parameterName == 'pProject') {
					parameterPrompt = me.tempParamList[i].get('parameterPrompt');
				}
			}
			
			if (field.getValue()) {
				if (me.lookupReference('fromRange' + clientParam).getValue().length != 0) {
					fromRange.enable();
					fromRange.focus();
					me.lookupReference('btnSubmitReport').enable();
				} else {
					fromRange.disable();
					Helper.showMessage(parameterPrompt + ' Error', 'Please select the client parameter to load projects.', null, Ext.MessageBox.ALERT);
					me.lookupReference('cbRange' + num).setValue(0);
				}
			} else {
				if (fromRange.getValue()) {
					fromRange.reset();
					var cbRange = me.lookupReference('cbRange' + num);
					if (cbRange.getValue() == 1) {
						cbRange.setValue(0);
					}
				}
				fromRange.disable();
				me.lookupReference('btnSubmitReport').disable();
				me.checkParamterIsEmpty();
			}
		}
	},
	
	createCombo : function(record, i, defaultValues, name) {
		var me = this;
		var cmb = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				reference : 'cbLookup' + i,
				listeners : {
					change : 'onLookupComboCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					name : name,
					margin : '0 0 0 10',
					valueField : 'sourceReportValue',
					displayField : 'sourceDisplayValue',
					queryMode : 'local',
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					store : me.populateStore(record),
					reference : 'cmbLookup' + i
				}]
			}]
		});

		return cmb;
	},

	createStatusCombo : function(record, i, defaultValues, name) {
		var me = this;
		var cmb = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				reference : 'cbLookup' + i,
				listeners : {
					change : 'onLookupStatusComboCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					name : name,
					margin : '0 0 0 10',
					valueField : 'sourceReportValue',
					displayField : 'sourceDisplayValue',
					queryMode : 'local',
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					store : me.populateStore(record),
					reference : 'cmbLookup' + i
				}]
			}]
		});

		return cmb;
	},

	onChangeCombo : function(cmb, field) {
		var me = this;
		var comboRef = cmb.getReference();
		var num = comboRef.replace('cmbLookup', '');
		var cmbLookup = 'cmbLookup' + num;
		var cbLookup = 'cbLookup' + num;
		if (me.lookupReference(cmbLookup).getValue() != null && me.lookupReference(cbLookup).getValue()) {
			me.lookupReference('btnSubmitReport').enable();
		} else {
			// me.lookupReference('btnSubmitReport').disable();
		}
	},

	onLookupComboCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbLookup', '');
			var cmbLookup = me.lookupReference('cmbLookup' + num);
			if (field.getValue()) {
				cmbLookup.enable();
				cmbLookup.focus();

				me.lookupReference('btnSubmitReport').enable();
			} else {
				if (cmbLookup.getValue()) {
					cmbLookup.setValue('');
				}
				cmbLookup.disable();
				me.lookupReference('btnSubmitReport').disable();
				me.checkParamterIsEmpty();
			}
		}
	},
	onLookupStatusComboCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbLookup', '');
			var cmbLookup = me.lookupReference('cmbLookup' + num);
			if (field.getValue()) {
				cmbLookup.enable();
				cmbLookup.focus();
			} else {
				if (cmbLookup.getValue()) {
					cmbLookup.setValue('');
				}
				cmbLookup.disable();
			}
		}
	},
	createDateRange : function(record, i, defaultValues, name) {
		var me = this;
		defaultValues = {};
		defaultValues.toDate = new Date();
		defaultValues.fromDate = new Date();
		var cbReference = 'cbdateRange' + i;
		var dateRange = // Ext.create('Ext.form.FieldSet',{
		Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : defaultValues.toDate == null ? false : true,
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				reference : cbReference,
				listeners : {
					change : 'onDateRangeCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'datefield',
					margin : '0 0 0 10',
					maxWidth : 100,
					name : name + '_from',
					format : Helper.getDefaultDateFormat(),
					submitFormat : 'Y-m-d',
					disabled : true,
					selectOnFocus : true,
					// value : defaultValues.fromDate == null ? new Date() : new Date(defaultValues.fromDate),
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					reference : 'fromDate' + i,
					listeners : {
						blur : 'onDateRangeBlur',
						focus : 'onDateRangeFocus'
					// change : 'updateFromToValue'
					}
				}]
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'datefield',
					margin : '0 0 0 20',
					maxWidth : 100,
					format : Helper.getDefaultDateFormat(),
					submitFormat : 'Y-m-d',
					name : name + '_to',
					selectOnFocus : true,
					disabled : true,
					// value : defaultValues.toDate == null ? new Date(): new Date(defaultValues.toDate),
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					reference : 'toDate' + i
				}]

			}]
		});

		return dateRange;
	},

	onDateRangeCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbdateRange', '');
			var fromDateRef = me.lookupReference('fromDate' + num);
			var toDateRef = me.lookupReference('toDate' + num);
			if (field.getValue()) {
				fromDateRef.enable();
				fromDateRef.focus();
				toDateRef.enable();
				me.lookupReference('btnSubmitReport').enable();
			} else {
				if (fromDateRef.getValue()) {
					fromDateRef.setValue('');
				}
				fromDateRef.disable();
				if (toDateRef.getValue()) {
					toDateRef.setValue('');
				}
				toDateRef.disable();
				me.lookupReference('btnSubmitReport').disable();
				me.checkParamterIsEmpty();
			}
		}
	},

	updateFromToValue : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentDateRef = field.getReference();
		var num = currentDateRef.replace('fromDate', '');
		var fromDateRef = 'fromDate' + num;
		var toDateRef = 'toDate' + num;
		if (field.getRawValue().length == 10) {
			if (currentDateRef != undefined && currentDateRef != null) {
				if (field.getRawValue() != '') {
					me.lookupReference(toDateRef).setValue(field.getRawValue());
					// me.lookupReference(toDateRef).focus();
					// me.lookupReference(toDateRef).selectText();
				}
				me.lookupReference('btnSubmitReport').enable();
			}
		} else {
			me.lookupReference(toDateRef).setValue('');
			// me.lookupReference('btnSubmitReport').disable();
		}
	},

	onDateRangeBlur : function(field, e) {
		var me = this;
		var currentDateRef = field.getReference();
		var num = currentDateRef.replace('fromDate', '');
		var fromDateRef = 'fromDate' + num;
		var toDateRef = 'toDate' + num;
		var toDateField = me.lookupReference(toDateRef)
		field.suspendEvents();
		if (e && e.stopEvent)
			e.stopEvent();
		toDateField.suspendEvents();
		if (fromDateCascade) {
			toDateField.setValue(field.getValue());
		}
		field.resumeEvents();
		toDateField.resumeEvents();
	},
	onDateRangeFocus : function(field) {
		var me = this;
		var currentDateRef = field.getReference();
		var num = currentDateRef.replace('fromDate', '');
		var fromDateRef = 'fromDate' + num;
		var toDateRef = 'toDate' + num;
		var toDateField = me.lookupReference(toDateRef);
		if (Ext.isEmpty(toDateField.getValue()) || field.getValue() != toDateField.getValue()) {
			fromDateCascade = true;
		} else {
			fromDateCascade = false;
		}
	},

	createEmployeeTypeRadioGroup : function(record, i, defaultValues) {
		var radioGrp = Ext.create('Ext.form.FieldSet', {
			title : record.get('parameterPrompt'),
			autoHeight : true,
			// layout : 'hbox',
			items : [{
				xtype : 'radiogroup',
				columns: 7,
	            vertical: true,
				reference : 'rdGrp' + i
			}]
		});

		this.requestRadioGroupItems(record, 'rdGrp' + i);
		return radioGrp;
	},
	
	createRadioGroup : function(record, i, defaultValues) {
		var radioGrp = Ext.create('Ext.form.FieldSet', {
			title : record.get('parameterPrompt'),
			autoHeight : true,
			// layout : 'hbox',
			items : [{
				xtype : 'radiogroup',
				reference : 'rdGrp' + i
			}]
		});

		this.requestRadioGroupItems(record, 'rdGrp' + i);
		return radioGrp;
	},
	requestRadioGroupItems : function(record, radioGroupReference) {
		var me = this;
		var store = Helper.getStoreObject('submitReportController/populateReportParam', 'CapsPay.model.reports.ReportParams', {
			sourceTable : record.get('sourceTable'),
			sourceDisplayValue : record.get('sourceDisplayValue'),
			sourceReportValue : record.get('sourceReportValue'),
			reportCode : record.get('reportCode'),
			reportId : record.get('reportId'),
			filter : record.get('filter'),
			searchValue : '',
			parameterId : record.get('parameterId'),
			eorId : Helper.getEorId()
		}, false);

		store.load(function(records, operation, success) {
			if (success) {
				var radiogrpItems = [];
				for (var i = 0; i < records.length; i++ ) {

					radiogrpItems.push({
						// xtype :'radio',
						margin : '0 0 0 20',
						name : record.get('parameterName'),
						boxLabel : records[i].get('sourceDisplayValue'),
						inputValue : records[i].get('sourceReportValue'),
						/* inputValue : records[i].get('sourceReportValue') == 'true' ? 1 : 1, */
						uncheckedValue : 0,
						checked : records[i].get('sourceReportValue') == records[i].get('defaultValue') ? true : false

					});
				}
				if (radiogrpItems.length > 0) {
					// Adding the radio buttons into
					// radio group
					me.lookupReference(radioGroupReference).add(radiogrpItems);
				}
			} else {
				radiogrpItems = [{
					margin : '0 0 0 20',
					name : 'r',
					boxLabel : 'Yes',
					inputValue : 1,
					uncheckedValue : 0,
					checked : true
				}, {
					margin : '0 0 0 20',
					name : 'r',
					boxLabel : 'No',
					inputValue : 2,
					uncheckedValue : 0,
					checked : false
				}];
				me.lookupReference(radioGroupReference).add(radiogrpItems);
			}
		});
	},

	createGenericTextField : function(record, i, defaultValues) {
		defaultValues = null;
		// var cbGenericTextFieldRef = 'cbGenericTextField' + i;
		var genericTextField = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : defaultValues == null ? false : true,
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				reference : 'cbGenericTextField' + i,
				listeners : {
					change : 'onGenericTextCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'textfield',
					margin : '0 0 0 10',
					value : defaultValues == null ? '' : defaultValues,
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					reference : 'txtGeneric' + i// ,
				// disabled:
				// '{!(cbGenericTextField'+i+').checked}'
				}]

			}]
		});

		return genericTextField;
	},

	onChangeText : function(d, field) {
		var me = this;
		var textRef = d.getReference();
		var num = textRef.replace('txtGeneric', '');
		var txtGeneric = 'txtGeneric' + num;
		var cbGenericTextField = 'cbGenericTextField' + num;
		if (me.lookupReference(txtGeneric).getValue() != '' && me.lookupReference(cbGenericTextField).getValue()) {
			me.lookupReference('btnSubmitReport').enable();
		} else {
			// me.lookupReference('btnSubmitReport').disable();
		}
	},

	onGenericTextCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbGenericTextField', '');
			var txtGeneric = me.lookupReference('txtGeneric' + num);
			if (field.getValue()) {
				txtGeneric.enable();
				txtGeneric.focus();
				me.lookupReference('btnSubmitReport').enable();
			} else {
				if (txtGeneric.getValue()) {
					txtGeneric.setValue('');
				}
				txtGeneric.disable();
				me.lookupReference('btnSubmitReport').disable();
				me.checkParamterIsEmpty();
			}
		}
	},

	createSSNTextFieldRange : function(record, i, defaultValues, name) {
		defaultValues = {};
		defaultValues.to = null;
		defaultValues.from = null;
		var genericTextFieldRange = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : defaultValues.to == null ? false : true,
				reference : 'cbTextFieldRange' + i,
				listeners : {
					change : 'onGenericTextFieldRangeCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'textfield',
					margin : '0 0 0 10',
					name : name + '_from',
					maskType : 'ssn',
					maskRe : /[+0-9]/,
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					value : defaultValues.from == null ? '' : defaultValues.from,
					reference : 'searchFrom' + i,
					listeners : {
						blur : 'onSearchRangeBlur',
						focus : 'onSearchRangeFocus'
					}
				}]

			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'textfield',
					margin : '0 0 0 20',
					name : name + '_to',
					maskType : 'ssn',
					maskRe : /[+0-9]/,
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					value : defaultValues.to == null ? '' : defaultValues.to,
					reference : 'searchTo' + i
				}]

			}]
		});

		return genericTextFieldRange;
	},

	createTextFieldSearch : function(record, i, defaultValues, name) {
		defaultValues = {};
		defaultValues.to = null;
		defaultValues.from = null;
		var genericTextFieldRange = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : defaultValues.to == null ? false : true,
				reference : 'cbTextFieldSearch' + i,
				listeners : {
					change : 'onGenericTextFieldSearchCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'textfield',
					margin : '0 0 0 10',
					name : name + '_from',
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					value : defaultValues.from == null ? '' : defaultValues.from,
					reference : 'searchTextFrom' + i,
					listeners : {
						blur : 'onSearchRangeBlur',
						focus : 'onSearchRangeFocus'
					}
				}]

			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'textfield',
					margin : '0 0 0 20',
					name : name + '_to',
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					value : defaultValues.to == null ? '' : defaultValues.to,
					reference : 'searchTextTo' + i
				}]

			}]
		});

		return genericTextFieldRange;
	},
	onGenericTextFieldSearchCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbTextFieldSearch', '');
			var searchFrom = me.lookupReference('searchTextFrom' + num);
			var searchTo = me.lookupReference('searchTextTo' + num);
			if (field.getValue()) {
				searchFrom.enable();
				searchFrom.focus();
				searchTo.enable();
				me.lookupReference('btnSubmitReport').enable();
			} else {
				if (searchFrom.getValue()) {
					searchFrom.setValue('');
				}
				if (searchTo.getValue()) {
					searchTo.setValue('');
				}
				searchFrom.disable();
				searchTo.disable();
				me.lookupReference('btnSubmitReport').disable();
				me.checkParamterIsEmpty();
			}
		}
	},
	
	createTextFieldRange : function(record, i, defaultValues, name) {
		defaultValues = {};
		defaultValues.to = null;
		defaultValues.from = null;
		var genericTextFieldRange = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [{
				columnWidth : 0.20,
				maxWidth : 100,
				xtype : 'displayfield',
				labelSeparator : '',
				fieldLabel : record.get('parameterPrompt')
			}, {
				columnWidth : 0.10,
				maxWidth : 15,
				xtype : 'checkbox',
				// checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
				margin : '1 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				// checked : defaultValues.to == null ? false : true,
				reference : 'cbTextFieldRange' + i,
				listeners : {
					change : 'onGenericTextFieldRangeCheckBoxClick'
				}
			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'textfield',
					margin : '0 0 0 10',
					name : name + '_from',
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					value : defaultValues.from == null ? '' : defaultValues.from,
					reference : 'searchFrom' + i,
					listeners : {
						blur : 'onSearchRangeBlur',
						focus : 'onSearchRangeFocus'
					}
				}]

			}, {
				columnWidth : 0.35,
				maxWidth : 350,
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'textfield',
					margin : '0 0 0 20',
					name : name + '_to',
					disabled : true,
					// disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					value : defaultValues.to == null ? '' : defaultValues.to,
					reference : 'searchTo' + i
				}]

			}]
		});

		return genericTextFieldRange;
	},

	onChangeTextRange : function(d, field) {
		var me = this;
		var textRef = d.getReference();
		var num = textRef.replace('searchFrom', '');
		var searchFrom = 'searchFrom' + num;
		var cbTextFieldRange = 'cbTextFieldRange' + num;
		if (me.lookupReference(searchFrom).getValue() != '' && me.lookupReference(cbTextFieldRange).getValue()) {
			me.lookupReference('btnSubmitReport').enable();
		} else {
			// me.lookupReference('btnSubmitReport').disable();
		}
	},

	onGenericTextFieldRangeCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbTextFieldRange', '');
			var searchFrom = me.lookupReference('searchFrom' + num);
			var searchTo = me.lookupReference('searchTo' + num);
			if (field.getValue()) {
				searchFrom.enable();
				searchFrom.focus();
				searchTo.enable();
				me.lookupReference('btnSubmitReport').enable();
			} else {
				if (searchFrom.getValue()) {
					searchFrom.setValue('');
				}
				if (searchTo.getValue()) {
					searchTo.setValue('');
				}
				searchFrom.disable();
				searchTo.disable();
				me.lookupReference('btnSubmitReport').disable();
				me.checkParamterIsEmpty();
			}
		}
	},

	checkParamterIsEmpty : function() {
		var me = this;
		var btnSubmitReport = me.lookupReference('btnSubmitReport');
		for (var i = 0; i < me.tempParamList.length; i++ ) {
			var parameterName = me.tempParamList[i].get('parameterName');
			// Lookup Combo
			if (me.lookupReference('cmbLookup' + i) != null) {
				if (me.lookupReference('cmbLookup' + i).getValue() != null && me.lookupReference('cbLookup' + i).getValue()) {
					btnSubmitReport.enable();
					if (parameterName == 'pStatus' || parameterName == 'pSortBy') {
						btnSubmitReport.disable();
					}
					break;
				} else if (me.lookupReference('cbLookup' + i).getValue()) {
					if (parameterName == 'pStatus' || parameterName == 'pSortBy') {
						btnSubmitReport.disable();
						break;
					} else {
						btnSubmitReport.enable();
					}
				}
			}
			// Lookup Range Combo
			if (me.lookupReference('fromRange' + i) != null) {
				if (me.lookupReference('fromRange' + i).getValue().length != 0 && me.lookupReference('cbRange' + i).getValue()) {
					btnSubmitReport.enable();
					break;
				} else if (me.lookupReference('cbRange' + i).getValue()) {
					btnSubmitReport.enable();
				}
			}
			// Lookup Range Date
			if (me.lookupReference('fromDate' + i) != null) {
				if (me.lookupReference('fromDate' + i).getValue() != '' && me.lookupReference('cbdateRange' + i).getValue()) {
					btnSubmitReport.enable();
					break;
				} else if (me.lookupReference('cbdateRange' + i).getValue()) {
					btnSubmitReport.enable();
				}
			}
			// Generic Text
			if (me.lookupReference('txtGeneric' + i) != null) {
				if (me.lookupReference('txtGeneric' + i).getValue() != '' && me.lookupReference('cbGenericTextField' + i).getValue()) {
					btnSubmitReport.enable();
					break;
				} else if (me.lookupReference('cbGenericTextField' + i).getValue()) {
					btnSubmitReport.enable();
				}
			}
			// Generic Text Range
			if (me.lookupReference('searchFrom' + i) != null) {
				if (me.lookupReference('searchFrom' + i).getValue() != '' && me.lookupReference('cbTextFieldRange' + i).getValue()) {
					btnSubmitReport.enable();
					break;
				} else if (me.lookupReference('cbTextFieldRange' + i).getValue()) {
					btnSubmitReport.enable();
				}
			}
			if (me.lookupReference('searchTextFrom' + i) != null) {
				if (me.lookupReference('searchTextFrom' + i).getValue() != '' && me.lookupReference('cbTextFieldSearch' + i).getValue()) {
					btnSubmitReport.enable();
					break;
				} else if (me.lookupReference('cbTextFieldSearch' + i).getValue()) {
					btnSubmitReport.enable();
				}
			}
		}
	},

	isValidateParams : function() {
		var me = this;
		var isValid = false;
		for (var i = 0; i < me.tempParamList.length; i++ ) {
			var parameterPrompt = me.tempParamList[i].get('parameterPrompt');
			// Lookup Combo
			if (me.lookupReference('cmbLookup' + i) != null) {
				if (me.lookupReference('cmbLookup' + i).getValue() != null && me.lookupReference('cbLookup' + i).getValue()) {
					isValid = true;
				} else if (me.lookupReference('cbLookup' + i).getValue()) {
					isValid = false;
					Helper.showMessage(parameterPrompt + ' Error', 'The Field value cannot be blank.', null, Ext.MessageBox.ALERT);
					break;
				}
			}
			// Lookup Range Combo
			if (me.lookupReference('fromRange' + i) != null) {
				if (me.lookupReference('fromRange' + i).getValue() != null && me.lookupReference('fromRange' + i).getValue().length != 0 && me.lookupReference('cbRange' + i).getValue()) {
					isValid = true;
				} else if (me.lookupReference('cbRange' + i).getValue()) {
					isValid = false;
					Helper.showMessage(parameterPrompt + ' Error', 'The Field value cannot be blank.', null, Ext.MessageBox.ALERT);
					break;
				}
			}
			// Lookup Range Date
			if (me.lookupReference('fromDate' + i) != null) {
				if (me.lookupReference('fromDate' + i).getValue() != null && me.lookupReference('cbdateRange' + i).getValue()) {
					if (me.lookupReference('toDate' + i).getValue() != null && (me.lookupReference('fromDate' + i).getValue() > me.lookupReference('toDate' + i).getValue())) {
						isValid = false;
						Helper.showMessage(parameterPrompt + ' Error', 'From date is more recent than the To date.', null, Ext.MessageBox.ALERT);
						break;
					} else if (me.lookupReference('cmbReportList').getSelection().get('reportCode') == 'TJ_401KSUM' && me.lookupReference('toDate' + i).getValue() != null) {
						var fromDate = new Date(me.lookupReference('fromDate' + i).getValue());
						var toDate = new Date(me.lookupReference('toDate' + i).getValue());
						var fromYear = fromDate.getFullYear();
						var toYear = toDate.getFullYear();
						if (fromYear != toYear) {
							isValid = false;
							Helper.showMessage(parameterPrompt + ' Error', 'Please enter a date range within the same year.', null, Ext.MessageBox.ALERT);
							break;
						} else {
							isValid = true;
						}
					} else {
						isValid = true;
					}
				} else if (me.lookupReference('cbdateRange' + i).getValue()) {
					isValid = false;
					Helper.showMessage(parameterPrompt + ' Error', 'The From value cannot be blank.', null, Ext.MessageBox.ALERT);
					break;
				}
			}
			// Generic Text
			if (me.lookupReference('txtGeneric' + i) != null) {
				if (me.lookupReference('txtGeneric' + i).getValue() != '' && me.lookupReference('cbGenericTextField' + i).getValue()) {
					isValid = true;
				} else if (me.lookupReference('cbGenericTextField' + i).getValue()) {
					isValid = false;
					Helper.showMessage(parameterPrompt + ' Error', 'The Field value cannot be blank.', null, Ext.MessageBox.ALERT);
					break;
				}
			}
			// Generic Text Range
			if (me.lookupReference('searchFrom' + i) != null) {
				if (me.lookupReference('searchFrom' + i).getValue() != '' && me.lookupReference('cbTextFieldRange' + i).getValue()) {
					if (me.lookupReference('searchTo' + i).getValue() != '' && (me.lookupReference('searchFrom' + i).getValue() > me.lookupReference('searchTo' + i).getValue())) {
						isValid = false;
						Helper.showMessage(parameterPrompt + ' Error', 'The From value cannot be less than the To value.', null, Ext.MessageBox.ALERT);
						break;
					} else if (isNaN(me.lookupReference('searchFrom' + i).getValue())) {
						isValid = false;
						Helper.showMessage(parameterPrompt + ' Error', 'For input string: "' + me.lookupReference('searchFrom' + i).getValue() + '"', null, Ext.MessageBox.ALERT);
						break;
					} else if (me.lookupReference('searchTo' + i).getValue() != '' && isNaN(me.lookupReference('searchTo' + i).getValue())) {
						isValid = false;
						Helper.showMessage(parameterPrompt + ' Error', 'For input string: "' + me.lookupReference('searchTo' + i).getValue() + '"', null, Ext.MessageBox.ALERT);
						break;
					} else {
						isValid = true;
					}
				} else if (me.lookupReference('cbTextFieldRange' + i).getValue()) {
					isValid = false;
					Helper.showMessage(parameterPrompt + ' Error', 'The From value cannot be blank.', null, Ext.MessageBox.ALERT);
					break;
				}
			}
			if (me.lookupReference('searchTextFrom' + i) != null) {
				if (me.lookupReference('searchTextFrom' + i).getValue() != '' && me.lookupReference('cbTextFieldSearch' + i).getValue()) {
					if (me.lookupReference('searchTextTo' + i).getValue() != '' && (me.lookupReference('searchTextFrom' + i).getValue() > me.lookupReference('searchTextTo' + i).getValue())) {
						isValid = false;
						Helper.showMessage(parameterPrompt + ' Error', 'The From value cannot be less than the To value.', null, Ext.MessageBox.ALERT);
						break;
					} else {
						isValid = true;
					}
				} else if (me.lookupReference('cbTextFieldSearch' + i).getValue()) {
					isValid = false;
					Helper.showMessage(parameterPrompt + ' Error', 'The From value cannot be blank.', null, Ext.MessageBox.ALERT);
					break;
				}
			}
		}
		return isValid;
	},

	populateStore : function(record) {

		var store = Helper.getStoreObject('submitReportController/populateReportParam', 'CapsPay.model.reports.ReportParams', {
			sourceTable : record.get('sourceTable'),
			sourceDisplayValue : record.get('sourceDisplayValue'),
			sourceReportValue : record.get('sourceReportValue'),
			reportCode : record.get('reportCode'),
			reportId : record.get('reportId'),
			filter : record.get('filter'),
			searchValue : '',			
			parameterId : record.get('parameterId'),
			eorId : Helper.getEorId()
		}, true);
		return store;
	},
	
	projectComboList : function(record) {
			var store = Helper.getStoreObject('submitReportController/populateReportParam', 'CapsPay.model.reports.ReportParams', {
			sourceTable : record.get('sourceTable'),
			sourceDisplayValue : record.get('sourceDisplayValue'),
			sourceReportValue : record.get('sourceReportValue'),
			reportCode : record.get('reportCode'),
			reportId : record.get('reportId'),
			filter : record.get('filter'),
			searchValue : '0',			
			parameterId : record.get('parameterId'),
			eorId : Helper.getEorId()
		}, true);
		return store;
	},

	buildDependencies : function() {

	},

	getAllParams : function() {
		var me = this;
		/* var params = []; */
		var params = new Ext.util.HashMap();
		for (var i = 0; i < me.tempParamList.length; i++ ) {
			var name = me.tempParamList[i].get('parameterName');
			// Lookup Range Combo
			if (me.lookupReference('fromRange' + i) != null) {
				if (me.lookupReference('fromRange' + i).getRawValue().length > 0) {
					params.add(name + '_from', me.lookupReference('fromRange' + i).getValue());
				} else {
					params.add(name + '_from', null);
				}
			}
			// Lookup Combo
			if (me.lookupReference('cmbLookup' + i) != null) {
					params.add(name, me.lookupReference('cmbLookup' + i).getValue());
			}
			// Lookup Range Date
			if (me.lookupReference('fromDate' + i) != null) {
				if (me.lookupReference('fromDate' + i).getRawValue() != '' && me.lookupReference('fromDate' + i).getRawValue().length == 10) {
					params.add(name + '_from', me.lookupReference('fromDate' + i).getRawValue());
				} else {
					params.add(name + '_from', null);
				}
			}
			if (me.lookupReference('toDate' + i) != null) {
				params.add(name + '_to', me.lookupReference('toDate' + i).getRawValue());
				if (me.lookupReference('toDate' + i).getRawValue() != '' && me.lookupReference('toDate' + i).getRawValue().length == 10) {
					params.add(name + '_to', me.lookupReference('toDate' + i).getRawValue());
				} else {
					params.add(name + '_to', null);
				}
			}
			// Generic Text
			if (me.lookupReference('txtGeneric' + i) != null) {
				if (me.lookupReference('txtGeneric' + i).getValue() != '') {
					if (name == 'pInvoice') {
						params.add(name + '_from', me.lookupReference('txtGeneric' + i).getValue());
						params.add(name + '_to', me.lookupReference('txtGeneric' + i).getValue());
					} else {
						params.add(name, me.lookupReference('txtGeneric' + i).getValue());
					}
				} else {
					params.add(name, null);
				}

			}
			// Generic Text Range
			if (me.lookupReference('searchFrom' + i) != null) {
				if (me.lookupReference('searchFrom' + i).getValue() != '') {
					params.add(name + '_from', me.lookupReference('searchFrom' + i).getValue());
				} else {
					params.add(name + '_from', null);
				}
			}
			if (me.lookupReference('searchTo' + i) != null) {
				if (me.lookupReference('searchTo' + i).getValue() != '') {
					params.add(name + '_to', me.lookupReference('searchTo' + i).getValue());
				} else {
					params.add(name + '_to', null);
				}
			}
			if (me.lookupReference('searchTextFrom' + i) != null) {
				if (me.lookupReference('searchTextFrom' + i).getValue() != '') {
					params.add(name + '_from', me.lookupReference('searchTextFrom' + i).getValue());
				} else {
					params.add(name + '_from', null);
				}
			}
			if (me.lookupReference('searchTextTo' + i) != null) {
				if (me.lookupReference('searchTextTo' + i).getValue() != '') {
					params.add(name + '_to', me.lookupReference('searchTextTo' + i).getValue());
				} else {
					params.add(name + '_to', null);
				}
			}
			if (me.lookupReference('rdGrp' + i) != null) {
				params.add(name, me.lookupReference('rdGrp' + i).items.get(0).getGroupValue());
			}
			if(me.tempParamList[i].data!=null && me.tempParamList[i].data!=undefined && (me.tempParamList[i].data.reportCode == 'TJ_GLSUMMARY' || me.tempParamList[i].data.reportCode == 'TJ_GLDETAIL')){
				params.add(name=='pInvoice_Group'?'pInvoiceGroup_from' : name+'_from', me.lookupReference('txtGeneric' + i).getValue()=="" ? null : me.lookupReference('txtGeneric' + i).getValue());
			}
		}
		return params.map;
	},

	onSubmitBtnClick : function() {
		var me = this;
		me.isSucess = false;
        var submitBtn = me.lookupReference('btnSubmitReport');
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var reportcmb = this.lookupReference('cmbReportList').getSelection();
		/*
		 * var currentForm = me.lookupReference('submitReportForm').getValues(); delete currentForm.undefined;
		 */
		if (me.isValidateParams()) {
			var currentForm = me.getAllParams();
			Ext.iterate(currentForm, function(key, value) {
				if (Ext.isArray(value)) {
					currentForm[key] = value.toString();
				}
			});
			var isSessionValid = true;
			Ext.Ajax.request({
				url: 'submitReportController/init',
				method: 'GET',
				async: false,
				success: function (response) {
					try {
						var data = Ext.decode(response.responseText);
						me.submitReportAccessT = data.submitReportT;
					} catch (e) {
						Ext.Msg.alert(
							'Error',
							'Unable to initialize Submit Report'
						);
					}
				},
				failure: function () {
					isSessionValid = false;
					Ext.Msg.alert('Session Timedout', 'Your session is expired/timeout. Please login again', function () {
						Helper.forceLogout();
					});
				}
			});
			if (!isSessionValid) {
				return;
			}
			currentForm.pRptFmt = me.lookupReference('rdGrpReportFormat').items.get(0).getGroupValue();
			currentForm.reportId = reportcmb.get('reportId');
			currentForm.isCrystal = reportcmb.get('isCrystal');
			currentForm.pdfOnly = reportcmb.get('isExportPdf');
			currentForm.userViewable = 1;
			currentForm.pUserId = Helper.getLoginUserId();
			currentForm.userName = Helper.getLoginData().userId;
			currentForm.peor = eorId;
			currentForm.reportSubmitType = 'UserSubmitted';
			currentForm.submitReportT = me.submitReportAccessT;
			if (currentForm.isCrystal == 1) {
				if (currentForm.pWorkState_from || currentForm.pWorkState_from == null) {
					var workState = currentForm.pWorkState_from;
					delete currentForm.pWorkState_from;
					currentForm.pWorkState = workState;
				}
			}
			var params = {
				params : Ext.encode(currentForm)
			};
			/*
			 * me.myMask = new Ext.LoadMask({ msg : 'Working, Please wait...', target : Ext.ComponentQuery.query('main-reports-submitreport')[0] }); me.myMask.show();
			 */

			
			var reportName = reportcmb.data.reportName;
			
			if(reportName == 'Sick Time Accrual Group' && currentForm.pSickAccrual != null){
				if( currentForm.pClientSickPoolIds_from != null || currentForm.pClient_from != null || currentForm.pInvoiceDate_from != null || currentForm.pSSN_from != null){
					me.toastAndInfo();
					me.sendAjaxRequest('submitReportController/submitReport', params, submitBtn);
				}else{
					Ext.Msg.alert('Error','Please select any one parameter along with Sick Report ');
					return;
				}
			} else if(reportName == 'Sick Time Accrual Group'){
					Ext.Msg.alert('Error','Sick Report is a required field');
					return;
			}
			if(reportName == 'Production Tax Credit - STATE'&& currentForm.pWorkState != null){
					me.toastAndInfo();
					me.sendAjaxRequest('submitReportController/submitReport', params, submitBtn);
			}else if(reportName == 'Production Tax Credit - STATE'){
					Ext.Msg.alert('Error','Work State is a required field');
					return;
			}
			if(reportName == 'Production Tax Credit - STATE(Excel)'&& currentForm.pWorkState!= null){
					me.toastAndInfo();
					me.sendAjaxRequest('submitReportController/submitReport', params, submitBtn);
			}else if(reportName == 'Production Tax Credit - STATE(Excel)'){
					Ext.Msg.alert('Error','Work State is a required field');
					return;
			}
			if(reportName == 'Batch Cover Sheet' && currentForm.p_Batch == null){
				Ext.Msg.alert('Error','Batch Id  is a required field');
					return;
			}
			if(reportName != 'Sick Time Accrual Group' && reportName != 'Production Tax Credit - STATE' && reportName != 'Production Tax Credit - STATE(Excel)'){
				me.toastAndInfo();
				me.sendAjaxRequest('submitReportController/submitReport', params, submitBtn);
			}
		}
	},
	
	toastAndInfo : function(){
		var me = this;
		Ext.toast({
				html : 'Report request submitted.',
				title : 'Submit Report',
				align : 't'
		});

		setTimeout(function() {
			Ext.MessageBox.hide();
			if (me.myMask != null) {
				me.myMask.hide();
				me.myMask = null;
			}
			if (!me.isSucess) {
				Helper.showMessage('Info', 'This report is taking longer than the 30" allowed. When the report is finished it will open in a new window or you can check in Report Manager where it can be downloaded.', null, Ext.MessageBox.ALERT);
			}
			}, 30000);
	},

	sendAjaxRequest : function(serviceUrl, paramsObject, submitBtn) {
		var me = this;
        submitBtn.setDisabled(true);

        // auto-enable after 5 seconds
        Ext.defer(function () {
            submitBtn.setDisabled(false);
        }, 5000);

		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 1500000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			// jsonData:paramsObject,
			params : paramsObject,
			success : function(response) {
				try {
					if (me.myMask != null) {
						me.myMask.hide();
						me.myMask = null;
					}
					me.isSucess = true;
					var result = Ext.decode(response.responseText);
					if (result.reportAuditId) {
						var param = {
							auditReportId : result.reportAuditId,
							userId : Helper.getLoginUserId()
						};
						me.sendAjaxRequestforDisplayReport('submitReportController/displaySubmitReport', param);
						Ext.MessageBox.hide();
					} else if (result.DUPLICATE != undefined) {
                        Ext.Msg.alert(
                            'Report In Progress',
                            result.DUPLICATE
                        );
                    } else if (result.ERROR != undefined) {
						Helper.showMessage('Error', result.ERROR, null, Ext.MessageBox.ERROR);
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					me.isSucess = true;
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (me.myMask != null) {
					me.myMask.hide();
					me.myMask = null;
				}
				me.isSucess = true;
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {

				}
			}
		});
	},

	PostToTarget : function(data, target, url) {
		// / <summary>Posts the data to the url and the response in displayed in the Iframe with id or specified target.</summary>
		// / <param name="data" type="JSON Object">The data to post to the server. Should be in key value pairs</param>
		// / <param name="target" type="String">Can be any of the following: _parent, _top, _child, _self, _blank or the frameID</param>
		// Reuse the Form also
		try {
			var pForm = $j('#formPost');
			pForm.remove();
			pForm = $j('<Form />').attr('id', 'formPost');
			$j('body').append(pForm);

			pForm.attr('action', url).attr('method', 'GET').attr('target', target);
			if (data.batches)
				pForm.batches = JSON.stringify(data.batches);
			for ( var key in data ) {
				var hdnVar = $j('<input />').attr('name', key).attr('value', data[key]).attr('type', 'hidden');
				pForm.append(hdnVar);

			}

			setTimeout(function() {
				pForm[0].submit();
			}, 100);
		} catch (err) {
			//console.log(err);
		}
	},

	sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
		var me = this;
		window.open(serviceUrl + "?auditReportId=" + paramsObject.auditReportId + "&userId=" + paramsObject.userId, "_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	},
	onSearchRangeBlur: function(field, e) {
		var me = this;
		var searchRangeRef = field.getReference();
		var suffix = searchRangeRef.replace(/^searchFrom|^searchTextFrom/, '');
		var searchToField = me.lookupReference('searchTo' + suffix);
		var searchTextToField = me.lookupReference('searchTextTo' + suffix);

		// Determine which target field to update
		var targetField = searchToField || searchTextToField;

		if (targetField) {
			field.suspendEvents();
			targetField.suspendEvents();

			if (e && e.stopEvent) {
				e.stopEvent();
			}

			if (me.searchRangeCascade) {
				targetField.setValue(field.getValue());
			}

			field.resumeEvents();
			targetField.resumeEvents();
		}
	}
	,
	onSearchRangeFocus: function(field) {
		var me = this;
		var searchRangeRef = field.getReference();
		var suffix = searchRangeRef.replace(/^searchFrom|^searchTextFrom/, '');

		var searchToField = me.lookupReference('searchTo' + suffix);
		var searchTextToField = me.lookupReference('searchTextTo' + suffix);

		// Safe guards for empty or undefined fields
		var searchToVal = searchToField ? searchToField.getValue() : null;
		var searchTextToVal = searchTextToField ? searchTextToField.getValue() : null;

		// Determine if cascade should be enabled
		me.searchRangeCascade = (
			(Ext.isEmpty(searchToVal) || field.getValue() !== searchToVal) ||
			(Ext.isEmpty(searchTextToVal) || field.getValue() !== searchTextToVal)
		);
	}

});
