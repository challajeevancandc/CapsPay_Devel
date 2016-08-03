Ext.define('CapsPay.view.mainview.reports.submitreports.SubmitReportController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.main-reports-submitreport-viewctrl',
	requires : [ 'CapsPay.model.reports.ReportParams' ],
	isSucess: false,
	myMask : null,
	tempParamList : null,
	
	onReportComboSelect : function(cmb, record, eOpts) {
		// write code here after report combo select
		this.lookupReference('submitReportForm').removeAll(true);
		// clearing all reference holder of child items of this
		// container
		this.lookupReference('submitReportForm').clearReferences();
		// get report params based upon report code
		this.getReportParams(record.get('reportCode'));
	},
	
	getReportParams : function(reportCode) {
		var me = this;
		// get the params list based upon report code
		var rptParamsStore = Helper.getStoreObject('submitReportController/getSubmitReportParams','CapsPay.model.reports.ReportParams', { 'reportCode' : reportCode }, false);
		rptParamsStore.load(function(records, operation, success) {
			if (success) {
				var paramsList = records;
				me.tempParamList = records;
				me.buildReportParamsUI(paramsList);
			}
		});

	},
	
	buildReportParamsUI : function(paramsList) {
		var selectedReport = this.lookupReference('cmbReportList').getSelection();
		var reportParamsFieldSet = this.lookupReference('submitReportForm');
		for (var i = 0; i < paramsList.length; i++) {
			var parameterType = paramsList[i].get('parameterType');
			var fields = null;
			switch (parameterType) {
			case 'LOOKUPRANGE':
			case 'LOOKUPRANGEV':
				if (paramsList[i].get('parameterName') == 'pClient') {
					fields = this.createClientRangeCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
				} else {
					fields = this.createRangeCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
				}
				
				break;
			/*
			 * case 'LOOKUPRANGEV': fields =
			 * this.createRangeCombo(paramsList[i],i); break;
			 * 
			 */
			case 'LOOKUPCOMBO':
				fields = this.createCombo(paramsList[i], i,'', paramsList[i].get('parameterName'));
				break;
			case 'DATERANGE':
				fields = this.createDateRange(paramsList[i], i ,'', paramsList[i].get('parameterName'));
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
				fields = this.createRadioGroup(paramsList[i], i);
				break;
			case 'GENERICTEXT':
				fields = this.createGenericTextField(paramsList[i], i);
				break;
			case 'SEARCHRANGE':
				if (paramsList[i].get('parameterName') == 'pSSN') {
					fields = this.createSSNTextFieldRange(paramsList[i], i , '' ,paramsList[i].get('parameterName'));
				} else {
					fields = this.createTextFieldRange(paramsList[i], i , '' ,paramsList[i].get('parameterName'));
				}
				
				break;
			default:
				console.log('REPORT PARAMETER NOT FOUND!');
				break;

			}
			if (fields != null)
				reportParamsFieldSet.add(fields);
		}
		// Adding report formats into field set
		var reportFormats = selectedReport.get('reportFormats');
		if (reportFormats != null && reportFormats != undefined
				&& !Ext.isEmpty(reportFormats)) {
			var radioBtns = [];
			Ext.Array.each(reportFormats.split(','), function(
					value, index) {
				radioBtns.push({
					// xtype :'radio',
					name : 'rptFmt',
					margin : '0 0 0 20',
					boxLabel : value,
					inputValue : value
				});
			});
			var fieldSetReportFormats = Ext.create(
					'Ext.form.FieldSet', {
						title : 'Report Format',
						autoHeight : true,
						autoDestroy : true,
						layout : 'hbox',
						items : [ {
							xtype : 'radiogroup',
							reference : 'rdGrpReportFormat',
							items : radioBtns
						} ]
					});

			// adding report formats to field set
			reportParamsFieldSet.add(fieldSetReportFormats);
			// setting default value of report format
			if (this.lookupReference('rdGrpReportFormat')
					&& this.lookupReference('rdGrpReportFormat').items)
				this.lookupReference('rdGrpReportFormat').items.get(0).setValue(true);
		}
		// Adding Submit Button in fieldset
		var submitBtn = Ext.create('Ext.container.Container', {
			style : 'text-align:center',
			items : [ {
				xtype : 'button',
				text : 'Submit Report',
				margin : '10 0 10 0',
				reference : 'btnSubmitReport',
				handler : 'onSubmitBtnClick'
			} ]

		});
		reportParamsFieldSet.add(submitBtn);
		// perform sizing of child items
		this.getView().updateLayout();
		// this.lookupReference('formSubmitReport').doLayout();
		// build dependency
		this.buildDependencies();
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
							items : [
									{
										columnWidth : 0.20,
										maxWidth : 100,
										xtype : 'displayfield',
										labelSeparator : '',
										fieldLabel : record.get('parameterPrompt')
									},
									{
										columnWidth : 0.10,
										maxWidth : 15,
										xtype : 'checkbox',
										margin : '1 0 0 10',
										inputValue : 1,
										uncheckedValue : 0,
										//checked : defaultValues == null ? false: true,
										//checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
										reference : 'cbRange'+ i,
										itemId : 'cbRange'+ i,
										listeners : {
											change : 'onLookupRangeComboCheckBoxClick'
										}
									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'combo',
											selectOnFocus : true,
											multiSelect: true,
											margin : '0 0 0 10',
											valueField : 'sourceReportValue',
											displayField : 'sourceDisplayValue',
											name : name + '_from',
											queryMode : 'local',
											//multiSelect : true,
											disabled : true,
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											store : me.populateStore(record),
											reference : 'fromRange'+ i,
											listConfig : {   
												minWidth : 430,
									            getInnerTpl : function() {
									                return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {sourceDisplayValue} </div>';
									            }
									        },
											listeners : {
												select : 'onClientComboSelect'
											}
										} ]
									} ]
						});
		if(defaultValues == null){
			Ext.ComponentQuery.query('#cbRange'+i)[0].setValue(false);
		}
		return lookupRangeCmb;
	},
	
	onClientComboSelect : function() {
		var me = this;
		var clientId = null;
		var num = null;
		var num1 = null
		for (var i = 0; i < me.tempParamList.length; i++) {
			var parameterName = me.tempParamList[i].get('parameterName');
			
			if (parameterName == 'pClient') {
				num = i;
			}
			if (parameterName == 'pProject') {
				num1 = i;
			}
		}
		
		clientId = me.lookupReference('fromRange' + num).getValue();
		var json = [];
		var selectedClients = "";
		for(var i =0 ; i < clientId.length ; i++) {
            if (clientId[i]) {
                if (selectedClients.length > 0) selectedClients += ',';
                selectedClients += "'" + clientId[i] + "'";
            }
        }
		if (num1 != null) {
			me.lookupReference('fromRange' + num1).getStore().removeAll();
	    	me.lookupReference('fromRange' + num1).clearValue();
	    	var projectStore = me.lookupReference('fromRange' + num1);
	    	if (clientId != null) {
	    		projectStore.getStore().getProxy().setExtraParams({
					sourceTable : me.tempParamList[num1].get('sourceTable'),
					sourceDisplayValue : me.tempParamList[num1].get('sourceDisplayValue'),
					sourceReportValue : me.tempParamList[num1].get('sourceReportValue'),
					sourceSql : me.tempParamList[num1].get('sourceSql'),
					filter : me.tempParamList[num1].get('filter'),
					searchValue : selectedClients
				});
	    		projectStore.getStore().load();
	    	}
		}
//		return store;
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
							items : [
									{
										columnWidth : 0.20,
										maxWidth : 100,
										xtype : 'displayfield',
										labelSeparator : '',
										fieldLabel : record.get('parameterPrompt')
									},
									{
										columnWidth : 0.10,
										maxWidth : 15,
										xtype : 'checkbox',
										margin : '1 0 0 10',
										inputValue : 1,
										uncheckedValue : 0,
										//checked : defaultValues == null ? false: true,
										//checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
										reference : 'cbRange'+ i,
										itemId : 'cbRange'+ i,
										listeners : {
											change : 'onLookupRangeComboCheckBoxClick'
										}
									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'combo',
											selectOnFocus : true,
											multiSelect: true,
											margin : '0 0 0 10',
											valueField : 'sourceReportValue',
											displayField : 'sourceDisplayValue',
											name : name + '_from',
											queryMode : 'local',
											//multiSelect : true,
											disabled : true,
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											store : me.populateStore(record),
											reference : 'fromRange'+ i,
											listConfig : {   
												minWidth : 430,
									            getInnerTpl : function() {
									                return '<div class="x-combo-list-item"><img src="' + Ext.BLANK_IMAGE_URL + '" class="chkCombo-default-icon chkCombo" /> {sourceDisplayValue} </div>';
									            }
									        }
										} ]
									} ]
						});
		if(defaultValues == null){
			Ext.ComponentQuery.query('#cbRange'+i)[0].setValue(false);
		}
		return lookupRangeCmb;
	},
	onLookupRangeComboCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbRange', '');
			var fromRange = 'fromRange' + num;
			var toRange = 'toRange' + num;
			if (field.getValue()) {
				this.lookupReference(fromRange).enable();
				this.lookupReference(fromRange).focus();
				// this.lookupReference(toRange).enable();
			} else {
				if(this.lookupReference(fromRange).getValue()) {
					this.lookupReference(fromRange).reset();
					var paramNum = null;
					for (var i = 0; i < this.tempParamList.length; i++) {
						var parameterName = this.tempParamList[i].get('parameterName');
						
						if (parameterName == 'pClient') {
							paramNum = i;
						}
						if (paramNum == num) {
						if (parameterName == 'pProject') {
							if (this.lookupReference('cbRange' + i).getValue() == 1) {
								this.lookupReference('cbRange' + i).setValue(0);
							}
						} else if (parameterName == 'pCPJob') {
							if (this.lookupReference('cbRange' + i).getValue() == 1) {
								this.lookupReference('cbRange' + i).setValue(0);
							}
						}
						}
					}
				}
				/*if(this.lookupReference(toRange).getValue()) {
					this.lookupReference(toRange).setValue('');
				}*/
				this.lookupReference(fromRange).disable();
				//this.lookupReference(toRange).disable();
			}
		}
	},
	createCombo : function(record, i, defaultValues,name) {
		var me = this;
		var cmb = Ext.create('Ext.container.Container', {
			layout : {
				type : 'column',
				pack : 'start'
			},
			margin : '5 0 0 0',
			items : [ {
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
				//checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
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
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					name: name,
					margin : '0 0 0 10',
					valueField : 'sourceReportValue',
					displayField : 'sourceDisplayValue',
					queryMode : 'local',
					disabled : true,
					//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
					store : me.populateStore(record),
					reference : 'cmbLookup' + i
				} ]
			} ]
		});

		return cmb;
	},
	onLookupComboCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbLookup', '');
			var cmbLookup = 'cmbLookup' + num;
			if (field.getValue()) {
				this.lookupReference(cmbLookup).enable();
				this.lookupReference(cmbLookup).focus();
			} else {
				if(this.lookupReference(cmbLookup).getValue()) {
					this.lookupReference(cmbLookup).setValue('');
				}
				this.lookupReference(cmbLookup).disable();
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
							items : [
									{
										columnWidth : 0.20,
										maxWidth : 100,
										xtype : 'displayfield',
										labelSeparator : '',
										fieldLabel : record.get('parameterPrompt')
									},
									{
										columnWidth : 0.10,
										maxWidth : 15,
										xtype : 'checkbox',
										margin : '1 0 0 10',
										inputValue : 1,
										uncheckedValue : 0,
										//checked : defaultValues.toDate == null ? false : true,
										//checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
										reference : cbReference,
										listeners : {
											change : 'onDateRangeCheckBoxClick'
										}
									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'datefield',
											margin : '0 0 0 10',
											maxWidth : 100,
											name : name + '_from',
											format : Helper.getDefaultDateFormat(),
											disabled : true,
											//value : defaultValues.fromDate == null ? new Date() : new Date(defaultValues.fromDate),
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											reference : 'fromDate'+ i,
											listeners : {
												blur : 'updateFromToValue'
											}
										} ]
									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'datefield',
											margin : '0 0 0 20',
											maxWidth : 100,
											format : Helper.getDefaultDateFormat(),
											name : name + '_to',
											disabled : true,
											//value : defaultValues.toDate == null ? new Date(): new Date(defaultValues.toDate),
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											reference : 'toDate'+ i
										} ]

									} ]
						});

		return dateRange;
	},

	onDateRangeCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbdateRange','');
			var fromDateRef = 'fromDate' + num;
			var toDateRef = 'toDate' + num;
			if (field.getValue()) {
				this.lookupReference(fromDateRef).enable();
				this.lookupReference(fromDateRef).focus();
				this.lookupReference(toDateRef).enable();
			} else {
				if(this.lookupReference(fromDateRef).getValue()) {
					this.lookupReference(fromDateRef).setValue('');
				}
				this.lookupReference(fromDateRef).disable();
				if(this.lookupReference(toDateRef).getValue()) {
					this.lookupReference(toDateRef).setValue('');
				}
				this.lookupReference(toDateRef).disable();
			}
		}
	},
	
	updateFromToValue : function(field, newValue, oldValue, eOpts) {
		var currentDateRef = field.getReference();
		if (field.getRawValue().length == 10) {
			if (currentDateRef != undefined && currentDateRef != null) {
				var num = currentDateRef.replace('fromDate','');
				var fromDateRef = 'fromDate' + num;
				var toDateRef = 'toDate' + num;
				if (field.getRawValue() != '') {
					this.lookupReference(toDateRef).setValue(field.getRawValue());
				}
			}
		}
	},
	createRadioGroup : function(record, i, defaultValues) {
		var radioGrp = Ext.create('Ext.form.FieldSet', {
			title : record.get('parameterPrompt'),
			autoHeight : true,
			//layout : 'hbox',
			items : [ {
				xtype : 'radiogroup',
				reference : 'rdGrp' + i
			} ]
		});

		this.requestRadioGroupItems(record, 'rdGrp' + i);
		return radioGrp;
	},
	requestRadioGroupItems : function(record, radioGroupReference) {
		var me = this;
		var store = Helper.getStoreObject('submitReportController/populateReportParamCombo','CapsPay.model.reports.ReportParams',
						{
							sourceTable : record.get('sourceTable'),
							sourceDisplayValue : record.get('sourceDisplayValue'),
							sourceReportValue : record.get('sourceReportValue'),
							sourceSql : record.get('sourceSql'),
							filter : record.get('filter'),
							searchValue : ''
						}, false);

		store.load(function(records, operation, success) {
					if (success) {
						var radiogrpItems = [];
						for (var i = 0; i < records.length; i++) {
							var sourceReportValue = 0;
							if (records[i].get('sourceReportValue') == 'true') {
								sourceReportValue = 1;
							} else if (records[i].get('sourceReportValue') == 1) {
								sourceReportValue = 1;
							}
							radiogrpItems.push({
										// xtype :'radio',
										margin : '0 0 0 20',
										name : record.get('parameterName'),
										boxLabel : records[i].get('sourceDisplayValue'),
										inputValue : records[i].get('sourceReportValue'),
										/*inputValue : records[i].get('sourceReportValue') == 'true' ? 1 : 1,*/
										uncheckedValue : 0,
										checked : sourceReportValue == 1 ? true : false

									});
						}
						if (radiogrpItems.length > 0) {
							// Adding the radio buttons into
							// radio group
							me.lookupReference(radioGroupReference).add(radiogrpItems);
						}
					} else {
						radiogrpItems = [ {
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
						} ];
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
							items : [
									{
										columnWidth : 0.20,
										maxWidth : 100,
										xtype : 'displayfield',
										labelSeparator : '',
										fieldLabel : record.get('parameterType')
									},
									{
										columnWidth : 0.10,
										maxWidth : 15,
										xtype : 'checkbox',
										margin : '1 0 0 10',
										inputValue : 1,
										uncheckedValue : 0,
										//checked : defaultValues == null ? false	: true,
										//checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
										reference : 'cbGenericTextField' + i,
										listeners : {
											change : 'onGenericTextCheckBoxClick'
										}
									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'textfield',
											margin : '0 0 0 10',
											value : defaultValues == null ? '' : defaultValues,
											disabled : true,
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											reference : 'txtGeneric' + i // ,
										// disabled:
										// '{!(cbGenericTextField'+i+').checked}'
										} ]

									} ]
						});

		return genericTextField;
	},
	onGenericTextCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbGenericTextField', '');
			var txtGeneric = 'txtGeneric' + num;
			if (field.getValue()) {
				this.lookupReference(txtGeneric).enable();
				this.lookupReference(txtGeneric).focus();
			} else {
				if(this.lookupReference(txtGeneric).getValue()) {
					this.lookupReference(txtGeneric).setValue('');
				}
				this.lookupReference(txtGeneric).disable();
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
							items : [
									{
										columnWidth : 0.20,
										maxWidth : 100,
										xtype : 'displayfield',
										labelSeparator : '',
										fieldLabel : record.get('parameterPrompt')
									},
									{
										columnWidth : 0.10,
										maxWidth : 15,
										xtype : 'checkbox',
										//checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
										margin : '1 0 0 10',
										inputValue : 1,
										uncheckedValue : 0,
										//checked : defaultValues.to == null ? false : true,
										reference : 'cbTextFieldRange' + i,
										listeners : {
											change : 'onGenericTextFieldRangeCheckBoxClick'
										}
									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'textfield',
											margin : '0 0 0 10',
											name : name + '_from',
											maskType: 'ssn',
											maskRe: /[+0-9]/,
											disabled : true,
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											value : defaultValues.from == null ? ''	: defaultValues.from,
											reference : 'searchFrom'+ i
										} ]

									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'textfield',
											margin : '0 0 0 20',
											name : name + '_to',
											maskType: 'ssn',
											maskRe: /[+0-9]/,
											disabled : true,
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											value : defaultValues.to == null ? '' : defaultValues.to,
											reference : 'searchTo' + i
										} ]

									} ]
						});

		return genericTextFieldRange;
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
							items : [
									{
										columnWidth : 0.20,
										maxWidth : 100,
										xtype : 'displayfield',
										labelSeparator : '',
										fieldLabel : record.get('parameterPrompt')
									},
									{
										columnWidth : 0.10,
										maxWidth : 15,
										xtype : 'checkbox',
										//checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
										margin : '1 0 0 10',
										inputValue : 1,
										uncheckedValue : 0,
										//checked : defaultValues.to == null ? false : true,
										reference : 'cbTextFieldRange' + i,
										listeners : {
											change : 'onGenericTextFieldRangeCheckBoxClick'
										}
									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'textfield',
											margin : '0 0 0 10',
											name : name + '_from',
											disabled : true,
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											value : defaultValues.from == null ? ''	: defaultValues.from,
											reference : 'searchFrom'+ i
										} ]

									},
									{
										columnWidth : 0.35,
										maxWidth : 350,
										xtype : 'container',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [ {
											xtype : 'textfield',
											margin : '0 0 0 20',
											name : name + '_to',
											disabled : true,
											//disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
											value : defaultValues.to == null ? '' : defaultValues.to,
											reference : 'searchTo' + i
										} ]

									} ]
						});

		return genericTextFieldRange;
	},
	onGenericTextFieldRangeCheckBoxClick : function(field, newValue, oldValue, eOpts) {
		var currentChkBoxRef = field.getReference();
		if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
			var num = currentChkBoxRef.replace('cbTextFieldRange', '');
			var searchFrom = 'searchFrom' + num;
			var searchTo = 'searchTo' + num;
			if (field.getValue()) {
				this.lookupReference(searchFrom).enable();
				this.lookupReference(searchFrom).focus();
				this.lookupReference(searchTo).enable();
			} else {
				if(this.lookupReference(searchFrom).getValue()) {
					this.lookupReference(searchFrom).setValue('');
				}
				if(this.lookupReference(searchTo).getValue()) {
					this.lookupReference(searchTo).setValue('');
				}
				this.lookupReference(searchFrom).disable();
				this.lookupReference(searchTo).disable();
			}
		}
	},
	
	populateStore : function(record) {
		var store = Helper.getStoreObject('submitReportController/populateReportParamCombo','CapsPay.model.reports.ReportParams',
						{
							sourceTable : record.get('sourceTable'),
							sourceDisplayValue : record.get('sourceDisplayValue'),
							sourceReportValue : record.get('sourceReportValue'),
							sourceSql : record.get('sourceSql'),
							filter : record.get('filter'),
							searchValue : ''
						}, true);
		return store;
	},
	buildDependencies : function() {

	},
	onSubmitBtnClick : function() {
		var me = this;
		me.isSucess = false;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var reportcmb = this.lookupReference('cmbReportList').getSelection();
		var currentForm = me.lookupReference('submitReportForm').getValues();
		Ext.iterate(currentForm, function(key, value) {
			if (Ext.isArray(value)){
				currentForm[key] = value.toString();
			}
		});
		delete currentForm.undefined;
		currentForm.reportId = reportcmb.get('reportId');
		currentForm.isCrystal = reportcmb.get('isCrystal');
		currentForm.pdfOnly = reportcmb.get('isExportPdf');
		currentForm.userViewable = 1;
		currentForm.pUserId = Helper.getLoginUserId();
		currentForm.userName = Helper.getLoginData().lastName;
		currentForm.peor = eorId;
		currentForm.reportSubmitType = 'UserSubmitted';
		currentForm.exportDirectory = '/var/export_dir';
	
		var params= {
				params:Ext.encode(currentForm)
		};
		
		/*JSONObject obj = JSONObject.fromObject(strRepresentation);
		Iterator i = obj.entrySet().iterator();
		while (i.hasNext()) {
		   Map.Entry e = (Map.Entry)i.next();
		   System.out.println("Key: " + e.getKey());
		   System.out.println("Value: " + e.getValue());
		}*/
		/*Type type = new TypeToken<Map<String, String>>(){}.getType();
		Map<String, String> myMap =gson.fromJson(params, type);*/
		//Helper.sendAjaxRequest(me, 'submitReportController/displayReport', me.prepareRequestObject(), me.lookupReference('formSubmitReport'), null, false, '', false);
		// write code after submit button click
//		Helper.showProgressWin('Working,Please wait...');
	    /*Ext.MessageBox.show({
			msg: 'Working, Please wait...',
			progressText: 'Working...',
			width:300,
			wait:true,
			waitConfig: {interval:200}
	    });*/
		
		me.myMask = new Ext.LoadMask({
		    msg    : 'Working, Please wait...',
		    target : Ext.ComponentQuery.query('main-reports-submitreport')[0]
		});
		me.myMask.show();
		
	    setTimeout(function(){
	        Ext.MessageBox.hide();
	        if (me.myMask != null) {
				me.myMask.hide();
				me.myMask = null;
			}
	        if(!me.isSucess) {
	        	Helper.showMessage('Info', 'This report is taking longer than the 30" allowed. When the report is finished it will open in a new window or you can check in Report Manager where it can be downloaded.', null, Ext.MessageBox.ALERT);
	        }
	    }, 30000);
		me.sendAjaxRequest('submitReportController/submitReport', params);
	},
	sendAjaxRequest : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout: 600000,
			method : 'POST',
			headers:{
				"Accept":"application/json"
			},
			//jsonData:paramsObject,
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
					}
				} catch (ex) {
					//Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	PostToTarget : function (data, target, url) {
	    /// <summary>Posts the data to the url and the response in displayed in the Iframe with id or specified target.</summary>
	    /// <param name="data" type="JSON Object">The data to post to the server. Should be in key value pairs</param>
	    /// <param name="target" type="String">Can be any of the following: _parent, _top, _child, _self, _blank or the frameID</param>
	    //Reuse the Form also
	    try {
	        var pForm = $j('#formPost');
	        pForm.remove();
	        pForm = $j('<Form />').attr('id', 'formPost');
	        $j('body').append(pForm);

	        pForm.attr('action', url).attr('method', 'GET').attr('target', target);
	        if (data.batches) pForm.batches = JSON.stringify(data.batches);
	        for (var key in data) {
	            var hdnVar = $j('<input />').attr('name', key).attr('value', data[key]).attr('type', 'hidden');
	            pForm.append(hdnVar);

	        }

	        setTimeout(function () { pForm[0].submit(); }, 100);
	    } catch (err) {
	        console.log(err);
	    }
	},
	sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
		var me = this;
		window.open(serviceUrl+"?auditReportId="+paramsObject.auditReportId+"&userId="+paramsObject.userId,"_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
            title: 'Reports',
            items: [{
                xtype: 'panel',
                layout: 'fit',
                id: 'reportPanel',
                height: '100%',
                width: '100%',
                html: '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'			                   
            }]
        });
        win.show();
        me.PostToTarget(paramsObject, "pdfiframe", serviceUrl); 
		return;
/*						Ext.Ajax.request({
							url : '/var/tmp',
							timeout: 360000,
//							method : 'POST',
							headers:{
								"Accept":"application/json"
							},
							//jsonData:paramsObject,
							method : 'GET',
							params : paramsObject,
							success : function(response) {
								try {
//									var result = Ext.decode(response.responseText);
									var win = Ext.create('Ext.window.Window', {
						                title: 'Reports',
						                         animCollapse: false,
						                items: [{
						                    xtype: 'panel',
						                    layout: 'fit',
						                    id: 'reportPanel',
						                    height: '100%',
						                    width: '100%',
						                    html: '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0" onload="return afterDocRendered(this);"/></iframe>',
						                    listeners: {
						                        afterrender: function (pnl) {
						                            pnl.setLoading(pnl.up('window').myMask, true);
						                        }
						                    }
						                }]
						            });
						            win.show();
//						            PostToTarget(params, "pdfiframe", global_url + 'Report/RunReport'); 

								} catch (ex) {
									//Hide the progress bar upon success of operation
									Ext.MessageBox.hide();
									Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

								}
							},
							failure : function(response) {
								if (response.responseText) {
									Ext.Msg.alert('Error', response.responseText);
								} else {
									Ext.Msg.alert('Whoops', 'Something wrong happened!');
								}
							}
						});*/
	}
});
