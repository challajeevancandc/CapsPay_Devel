/**
 * Main's reports - Submit reports viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.reports.submitreports.SubmitReportController', {
					extend : 'Ext.app.ViewController',
					alias : 'controller.main-reports-submitreport-viewctrl',
					requires : [ 'CapsPay.model.reports.ReportParams' ],
					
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
								fields = this.createRangeCombo(paramsList[i], i, '', paramsList[i].get('parameterName'));
								break;
							/*
							 * case 'LOOKUPRANGEV': fields =
							 * this.createRangeCombo(paramsList[i],i); break;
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
								fields = this.createTextFieldRange(paramsList[i], i , '' ,paramsList[i].get('parameterName'));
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
					createRangeCombo : function(record, i, defaultValues, name) {
						var me = this;
						var lookupRangeCmb = Ext.create('Ext.container.Container', {
											layout : {
												type : 'column',
												pack : 'start'
											},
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
														margin : '0 0 0 10',
														inputValue : 1,
														uncheckedValue : 0,
														//checked : defaultValues == null ? false: true,
														checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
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
															margin : '0 0 0 10',
															valueField : 'sourceReportValue',
															displayField : 'sourceDisplayValue',
															name : name + 'From',
															queryMode : 'local',
															multiSelect : true,
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															store : me.populateStore(record),
															reference : 'fromRange'+ i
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
															xtype : 'combo',
															selectOnFocus : true,
															margin : '0 0 0 20',
															valueField : 'sourceReportValue',
															name: name + 'To',
															displayField : 'sourceDisplayValue',
															queryMode : 'local',
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															store : me.populateStore(record),
															reference : 'toRange'+ i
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
								this.lookupReference(toRange).enable();
							} else {
								this.lookupReference(fromRange).disable();
								this.lookupReference(toRange).disable();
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
								margin : '0 0 0 10',
								inputValue : 1,
								uncheckedValue : 0,
								checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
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
									disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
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
							} else {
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
														margin : '0 0 0 10',
														inputValue : 1,
														uncheckedValue : 0,
														//checked : defaultValues.toDate == null ? false : true,
														checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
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
															name : name + 'From',
															format : 'm/d/Y',
															value : defaultValues.fromDate == null ? new Date() : new Date(defaultValues.fromDate),
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															reference : 'fromDate'+ i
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
															format : 'm/d/Y',
															name : name + 'To',
															value : defaultValues.toDate == null ? new Date(): new Date(defaultValues.toDate),
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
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
								this.lookupReference(toDateRef).enable();
							} else {
								this.lookupReference(fromDateRef).disable();
								this.lookupReference(toDateRef).disable();
							}
						}
					},
					createRadioGroup : function(record, i, defaultValues) {
						var radioGrp = Ext.create('Ext.form.FieldSet', {
							title : record.get('parameterPrompt'),
							autoHeight : true,
							layout : 'hbox',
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
											radiogrpItems.push({
														// xtype :'radio',
														margin : '0 0 0 20',
														name : record.get('parameterName'),
														boxLabel : records[i].get('sourceDisplayValue'),
														inputValue : records[i].get('sourceReportValue') == 'true' ? 1 : 1,
														uncheckedValue : 0,
														checked : records[i].get('sourceReportValue') == 'true' ? true : false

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
														margin : '0 0 0 10',
														inputValue : 1,
														uncheckedValue : 0,
														//checked : defaultValues == null ? false	: true,
														checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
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
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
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
							} else {
								this.lookupReference(txtGeneric).disable();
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
														checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
														margin : '0 0 0 10',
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
															name : name + 'From',
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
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
															name : name + 'To',
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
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
								this.lookupReference(searchTo).enable();
							} else {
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
						debugger;
						var me = this;
						var reportcmb = this.lookupReference('cmbReportList').getSelection();
						var currentForm = me.lookupReference('submitReportForm').getValues();
						delete currentForm.undefined;
						currentForm.reportId = reportcmb.get('reportId');
						currentForm.isCrystal = reportcmb.get('isCrystal');
						currentForm.pdfOnly = reportcmb.get('isExportPdf');
						currentForm.userViewable = 1;
						currentForm.userId = Helper.getLoginUserId();
						currentForm.userName = Helper.getLoginData().lastName;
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
							me.sendAjaxRequest('submitReportController/submitReport', params);
						alert('submit report button click');
					},
					sendAjaxRequest : function(serviceUrl, paramsObject) {
						debugger;
						var me = this;
						Ext.Ajax.request({
							url : serviceUrl,
							timeout: 120000, //120 seconds
							method : 'POST',
							headers:{
								"Accept":"application/json"
							},
							//jsonData:paramsObject,
							params : paramsObject,
							success : function(response) {
								try {
									var result = Ext.decode(response.responseText);
									if (result.reportAuditId) {
										var param = {
												auditReportId : result.reportAuditId,
												userId : Helper.getLoginUserId()
										}
										me.sendAjaxRequestforDisplayReport('submitReportController/displayReport', param);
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
					
					sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
						debugger;
						var me = this;
						Ext.Ajax.request({
							url : serviceUrl,
							timeout: 120000, //120 seconds
//							method : 'POST',
							/*headers:{
								"Accept":"application/json"
							},*/
							//jsonData:paramsObject,
							method : 'GET',
							params : paramsObject,
							success : function(response) {
								try {
//									var result = Ext.decode(response.responseText);
									 

							                //url
							                var popUp = Ext.create('Ext.window.Window', {
							                    //header:false,
							                    height: 800,
							                    modal:true, 
							                    width: 1024,
							                    layout:'anchor',
							                    anchor:"100% 100%",
							                    title:'Proposal Output',
							                    maximizable: true,
							                    minimizable: true
							                });
							                popUp.add({html: '<iframe height="730", width="1000" src="'+ response.responseText +'"></iframe>'});
							                popUp.add({
							                    xtype: 'button',
							                    width: '80',
							                    cls: 'close-button',
							                    handler: function(){
							                        var win = Ext.WindowManager.getActive();
							                        if (win) {
							                        win.close();
							                        }
							                    }
							                });
							                popUp.show();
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
					}
				});
