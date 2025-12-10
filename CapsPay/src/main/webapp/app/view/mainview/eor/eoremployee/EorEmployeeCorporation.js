/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorporation', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters'],
	xtype : 'eoremployee-corporation',
	// added property to get the grid object and form
	// dynamically
	gridReference : 'eoremployeecorporationGrid',
	formReference : 'eoremployeecorporationForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeCorporationForm',
		bodyPadding : 5,
		margin : '5 0 0 0',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			pack : 'start'
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'eorEmployeeCorporation Id',
			hidden : true,
			name : 'eorEmployeeCorporationId'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount'
		}, {
			xtype: 'datefield',
			fieldLabel: 'Loan Out Submitted Date',
			hidden : true,
			name : 'loanOutSubmittedDate'
		}, {
			xtype: 'fieldcontainer',
			layout: {
				type: 'hbox',
				align: 'top'
			},
			defaults: {
				labelSeparator: '',
				labelWidth : 120
			},
			items: [{
				xtype: 'customtextfield',
				fieldLabel: 'Federal TIN/EIN',
				width: 250,
				margin : '5 0 0 5',
				allowBlank: false,
				maxLength: 9,
				minLength: 9,
				reference: 'txtEorCorpFEIN',
				name: 'fedId',
				listeners: {
					blur: 'onFEINCheck'
				}
			}, {
				xtype: 'checkbox',
				fieldLabel: 'W9 Received',
				width: 150,
				inputValue: 1,
				uncheckedValue: 0,
				reference: 'w9Received',
				name: 'isW9Received',
				labelAlign: 'left',
				labelPad: 0,
				labelWidth: 100,
				margin: '5 0 0 25',
				listeners: {
					change: 'onW9ReceivedChange'
				}
			}, {
				xtype: 'datefield',
				fieldLabel: 'Last W9 Verified Date',
				width: 260,
				labelWidth: 140,
				labelAlign: 'left',
				labelPad: 0,
				margin: '5 10 0 0',
				format: Helper.getDefaultDateFormat(),
				reference: 'lastW9VerifiedDate',
				name: 'lastW9VerifiedDate'
			}]
		}, {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				labelSeparator : ''
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Corporate Name',
				margin : '5 0 0 5',
				width : 300,
				maxLength : 45,
				allowBlank : false,
				reference : 'txtEorCorpName',
				name : 'corpName'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Corporation Type',
				margin : '5 0 0 10',
				forceSelection : true,
				allowBlank : false,
				labelWidth: 120,
				width : 295,
				bind : {
					store : '{corporationTypeComboList}'
				},
				valueField : 'corpType',
				displayField : 'corporationTypeValue',
				queryMode : 'local',
				reference : 'corpType',
				name : 'corpType',
				tabIndex : 4,
                listConfig: {
					getInnerTpl: function () {
						// Always check disabled flag at render time
						return '<div class="corp-item {[!Permission.getIsMasterAdmin() && values.disabled ? "corp-item-disabled" : ""]}">{corporationTypeValue}</div>';
					}
                },
				listeners : {
					afterrender: function (combo) {
						if (!Permission.getIsMasterAdmin()) { // ← non-admin
							var vm = combo.lookupViewModel && combo.lookupViewModel();
							if (vm) {
								var vmStore = vm.getStore('corporationTypeComboList');
								if (vmStore && combo.getStore() !== vmStore) {
									combo.setStore(vmStore);
								}
							}
						}
					},
					expand: function (combo) {
						if (!Permission.getIsMasterAdmin()) { // ← non-admin
							var store = combo.getStore();
                            // List of corpTypes to disable for non-admins
                            var disableTypes = ['P', 'K'];
                            Ext.Array.forEach(disableTypes, function (type) {
                                var rec = store && store.findRecord('corpType', type, 0, false, true, true);
                                if (rec && rec.get('disabled') !== true) {
                                    rec.set('disabled', true);
                                }
                            });
							var picker = combo.getPicker && combo.getPicker();
							if (picker && picker.refresh) {
								picker.refresh(); // re-render with template (tpl)
							}
						}
					},
					beforeselect: function (combo, record) {
						if (!Permission.getIsMasterAdmin() && record.get('disabled')) {
							return false; // prevent selecting disabled item
						}
					},
					select : 'onCorpTypeComboSelect'
				}
			}]
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Active',
			valueField : 'statusId',
			displayField : 'corpStatus',
			value : '1',
			queryMode : 'local',
			forceSelection : true,
			reference : 'corpStatus',
			width : 230,
			margin : '5 0 0 5',
			bind : {
				store : '{employeeCorpStatusList}'
			},
			name : 'isActive'
		}, {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				labelSeparator : ''
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Address1',
				margin : '5 0 0 5',
				width : 300,
				name : 'address1',
				reference : 'corpAddress1',
				maxLength : 50
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Address2',
				margin : '5 0 0 10',
				width : 300,
				name : 'address2',
				reference : 'corpAddress2',
				maxLength : 50
			}]
		}, {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				labelSeparator : ''
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'City',
				margin : '5 0 0 5',
				width : 300,
				maxLength : 50,
				reference : 'corpCity',
				name : 'city'
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'State',
					labelWidth : 120,
					valueField : 'state',
					displayField : 'state',
					queryMode : 'local',
					tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
					width : 200,
					margin : '5 0 0 10',
					bind : {
						store : '{stateComboCorpList}'
					},
					listConfig : {
						minWidth : 200
					},
					reference : 'cmbEorCorpState',
					name : 'state'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					forceSelection : true,
					fieldLabel : 'Country',
					labelWidth : 60,
					valueField : 'iso',
					displayField : 'name',
					value : Helper.getDefaultCountry(),
					queryMode : 'local',
					value : 'US',
					reference : 'cmbEorCorpCountry',
					width : 300,
					margin : '5 0 0 10',
					bind : {
						store : '{countryCorpList}'
					},
					listConfig : {
						minWidth : 200
					},
					listeners : {
						select : 'onCountryComboCorpSelect'
					},
					name : 'country'
				}]
			}]
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			margin : '5 0 0 5',
			width : 230,
			maxLength : 10,
			reference : 'cmbEorCorpZip',
			name : 'zip'
		}, {
            xtype: 'fieldcontainer',
            layout: {
                type: 'hbox',
                align: 'start'
            },
            items: [
                {
                    xtype: 'fieldcontainer',
                    layout: {
                        type: 'vbox',
                        align: 'start'
                    },
                    items: [
                        {
                            xtype : 'fieldcontainer',
                            layout : {
                                type : 'hbox',
                                pack : 'start'
                            },
                            defaults : {
                                labelWidth : 120,
                                labelSeparator : ''
                            },
                            items : [{
                                xtype : 'textfield',
                                fieldLabel : 'Phone 1',
                                margin : '5 0 0 5',
                                width : 300,
                                name : 'phone1',
                                reference : 'corpPhone1',
                                maxLength : 20,
                                maskType : 'phone',
                                maskRe : /[+0-9]/
                            }, {
                                xtype : 'textfield',
                                fieldLabel : 'Phone 2',
                                margin : '5 0 0 10',
                                width : 300,
                                name : 'phone2',
                                reference : 'corpPhone2',
                                maxLength : 20,
                                maskType : 'phone',
                                maskRe : /[+0-9]/
                            }]
                        }, {
                            xtype : 'fieldcontainer',
                            layout : {
                                type : 'hbox',
                                pack : 'start'
                            },
                            defaults : {
                                xtype : 'checkbox',
                                labelWidth : 160,
                                labelSeparator : '',
                                width : 300,
                                inputValue : 1,
                                uncheckedValue : 0
                            },
                            items : [{
                                fieldLabel : 'Same as Permanent Address',
                                margin : '5 0 0 5',
                                reference : 'sameAsPermanentAddress',
                                name : 'isSameAsPermanentAddress',
                                listeners : {
                                    change : 'onSameAsPermanentAddressChange'
                                }
                            }, {
                                fieldLabel : 'Same as Mailing Address',
                                margin : '5 0 0 10',
                                reference : 'sameAsMailingAddress',
                                name : 'isSameAsMailingAddress',
                                listeners : {
                                    change : 'onSameAsMailingAddressChange'
                                }
                            }]
                        }, {
                            xtype : 'fieldcontainer',
                            layout : {
                                type : 'hbox',
                                pack : 'start'
                            },
                            defaults : {
                                labelWidth : 120,
                                labelSeparator : ''
                            },
                            items : [{
                                xtype : 'displayfield',
                                fieldLabel : 'Update UserId',
                                margin : '5 0 0 5',
                                width : 300,
                                name : 'userId'
                            }, {
                                xtype : 'displayfield',
                                fieldLabel : 'Update Date',
                                margin : '5 0 0 10',
                                width : 300,
                                name : 'updateDatetime'
                            }]
                        }
                    ]
                },
                // Letter of Indemnification (LOI)
                {
                    xtype: 'fieldset',
                    title: 'Letter of Indemnification (LOI)',
                    reference: 'letterOfIndemnification',
                    margin: '-10 0 0 20',
                    disabled: true,
                    items: [
                        {
                            xtype: 'form',
                            border: false,
                            reference: 'eorEmployeeDataLOIForm',
                            items: [
                                {
                                    xtype : 'container',
                                    margin : 5,
                                    layout : {
                                        type : 'column',
                                        pack : 'start'
                                    },
                                    items : [{
                                        xtype : 'container',
                                        layout : 'vbox',
                                        defaults : {
                                            labelWidth : 100,
                                            labelSeparator : ''
                                        },
                                        items : [{
                                            xtype : 'checkbox',
                                            fieldLabel : 'LOI Received',
                                            reference : 'loiReceived',
                                            name : 'isLOIReceived',
                                            inputValue : 1,
                                            width : 100,
                                            uncheckedValue : 0,
                                            labelWidth : 80
                                        }]
                                    },{
                                        xtype : 'container',
                                        layout : 'vbox',
                                        defaults : {
                                            labelWidth : 100,
                                            labelSeparator : ''
                                        },
                                        items : [{
                                            xtype : 'datefield',
                                            fieldLabel : 'LOI Received Date',
                                            margin : '0 0 0 20',
                                            labelWidth : 100,
                                            width : 210,
                                            format : Helper.getDefaultDateFormat(),
                                            hidden : false,
                                            reference : 'loiReceivedDate',
                                            name : 'isLOIReceivedDate'
                                        }]
                                    }, {
                                        xtype : 'container',
                                        margin : '0 0 0 10',
                                        layout : 'vbox',
                                        defaults : {
                                            labelWidth : 100,
                                            labelSeparator : ''
                                        },
                                        items : [{
                                            xtype : 'datefield',
                                            fieldLabel : 'LOI Expiry Date',
                                            margin : '0 0 0 10',
                                            labelWidth : 90,
                                            width : 210,
                                            format : Helper.getDefaultDateFormat(),
                                            hidden : false,
                                            reference : 'loiExpiryDate',
                                            name : 'isLOIExpiryDate',
                                            tabIndex : 11
                                        }]
                                    }]
                                },{
                                    xtype : 'container',
                                    layout : {
                                        type : 'hbox',
                                        pack : 'start'
                                    },
                                    defaults : {
                                        labelWidth : 120,
                                        labelSeparator : ''
                                    },
                                    items : [{
                                        xtype : 'displayfield',
                                        fieldLabel : 'Update UserId',
                                        margin : '5 0 0 5',
                                        width : 300,
                                        name : 'loiUserId',
                                        reference : 'loiUpdateUserId'
                                    },{
                                        xtype : 'displayfield',
                                        fieldLabel : 'Update UserId',
                                        margin : '5 0 0 5',
                                        width : 300,
                                        hidden : true,
                                        name : 'loiUpdatedBy',
                                        reference : 'loiUpdatedBy'
                                    }, {
                                        xtype : 'displayfield',
                                        fieldLabel : 'Update Date',
                                        margin : '5 0 0 10',
                                        width : 300,
                                        name : 'loiUpdateDatetime',
                                        reference : 'loiUpdateDate'
                                    }]
                                }
                            ]
                        }
                    ]
                }
            ]
        }]
	}, {
		xtype : 'fieldset',
		title : 'Corporation State IDs',
		reference : 'fieldSetCorpState',
		margin : '0 0 10 20',
		collapsible : false,
		maxWidth : 1130,
		width : '100%',
		cls : 'garnishmentTab',
		items : [{
		}]
	}]
});