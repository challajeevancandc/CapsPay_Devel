/**
 * This is NonSymTax form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytax.NonSymTaxForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'nonsymtaxform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
//	defaults : {
//		xtype : 'customtextfield',
//		layout : 'anchor',
//		
//	},
	items: [
	        //1st column
	        {
	            xtype: 'fieldcontainer',
	            layout: {
	                type: 'hbox',
//	                align: 'stretchmax'
	            },
	            items: [
	                {
	                    xtype: 'combobox',
//	                    flex: 1,
	                    width: 375,
	                    labelWidth:130,
	                    fieldLabel: 'Tax Type'
	                },
	                {
	        			xtype:'button',
	        			iconCls : 'magnifier-icon',
	        			tooltip : 'Find TaxType'
//	        			,
//	        			listeners : {
//	        				click : 'onLogOffBtnClick'
//	        			}
	        		},
	                {
	                	xtype:'tbspacer',
	                	width:10
	                },
	                {
	                    xtype: 'combobox',
//	                    flex: 1,
	                    width: 375,
	                    labelWidth:130,
	                    fieldLabel: 'Tax Type to Replace'
	                },
	                {
	        			xtype:'button',
	        			iconCls : 'magnifier-icon',
	        			tooltip : 'Find TaxType'
//	        			,
//	        			listeners : {
//	        				click : 'onLogOffBtnClick'
//	        			}
	        		}
	            ]
	        },
	      //1st column ends
	      //2nd column
	        {
	            xtype: 'fieldcontainer',
	            layout: {
	                type: 'hbox',
	                align: 'stretchmax'
	            },
	            items: [
	                {
	                    xtype: 'fieldcontainer',
//	                    flex: 1,
	                    layout: {
	                        type: 'hbox',
	                        align: 'stretchmax'
	                    },
	                    items: [
	                        {
	                            xtype: 'checkboxfield',
	                            fieldLabel: 'Is Active',
	                            labelWidth:130,
	                        },
	                        {
	                            xtype: 'datefield',
	                            flex: 0.5,
	                            width: 230,
	                            fieldLabel: 'Effective Date'
	                        }
	                    ]
	                },
	                {
	                	xtype:'tbspacer',
	                	width:10
	                },
	                {
	                    xtype: 'checkboxfield',
//	                    flex: 1,
	                    labelWidth:150,
	                    fieldLabel: 'Replace Other Local Tax'
	                }
	            ]
	        },
	      //2nd column ends
	      //3rd column
	        {
	            xtype: 'fieldcontainer',
	            layout: {
	                type: 'hbox',
	                align: 'stretch'
	            },
	            items: [
	                {
	                    xtype: 'fieldcontainer',
	                    items: [
	                        {
	                        	xtype : 'combo',
	            				fieldLabel : 'EOR',
	            				valueField : 'id',
	            				forceSelection : true,
	            				labelWidth : 130,
	            				displayField : 'corpCode',
	            				queryMode : 'local',
	            				itemId:'eorListCmbId',
	            				reference : 'eorListCmb',
	            				bind : {
	            					store : '{eorList}'
	            				}
	                        },
	                        {
	                            xtype: 'combobox',
	                            width: 370,
	                            fieldLabel: 'Client',
	                            labelWidth:130,
	                        },
	                        {
	                            xtype: 'checkboxfield',
	                            fieldLabel: 'Is Client List Exempt',
	                            labelWidth:130
	                        }
	                    ]
	                },
	                {
	                	xtype:'tbspacer',
	                	width:10
	                },
	                {
	                    xtype: 'fieldcontainer',
	                    layout: {
	                        type: 'vbox',
	                        align: 'stretchmax',
	                        pack:'start'
	                    },
	                    items: [
	                        {
	                            xtype: 'displayfield'
	                        },
	                        {
	                            xtype: 'button',
	                            iconCls:'rightarrow-icon'
	                        },
	                        {
	                            xtype: 'button',
	                            iconCls:'leftarrow-icon',
	                            margin:'5 0 0 0'
	                        }
	                    ]
	                },
	                {
	                	xtype:'tbspacer',
	                	width:10
	                },
	                {
	                    xtype: 'fieldcontainer',
//	                    flex: 1,
	                    items: [
	                        {
	                            xtype: 'grid',
	                            width: 382,
	                            height:100,
	                            border:true,
	                            autoScroll:true,
	                            columns: [
	                                {
	                                    dataIndex: 'clientName',
	                                    text: 'Client List',
	                                    flex:1
	                                }
	                            ]
	                        }]
	                }
	            ]
	        },
	      //3rd column ends
	      //4th columns
	        {
	            xtype: 'fieldcontainer',
	           layout: {
	                type: 'hbox',
//	                align: 'stretch',
	                pack:'start'
	            },
	            items: [
	                {
	                    xtype: 'fieldcontainer',
	                    items: [
	                        {
	                            xtype: 'checkboxfield',
	                            fieldLabel: 'All Employee Types Except Corps',
	                            labelWidth:130
	                        },
	                        {
	                            xtype: 'combobox',
	                            fieldLabel: 'Calc By',
	                            labelWidth:130,
							    bind : {
								    	store : '{calcByList}'
							    },
							    valueField : 'calcByValue',
							    displayField : 'calcByDescription',
							    queryMode : 'local',
							    forceSelection : true,
							    name:'calcBy'
	                        },
	                        {
	                            xtype: 'numberfield',
	                            fieldLabel: 'Tax Rate',
	                            labelWidth:130
	                        },
	                        {
	                            xtype: 'fieldcontainer',
	                            layout: {
	                                type: 'hbox',
	                                align: 'stretchmax'
	                            },
	                            items: [
	                                {
	                                    xtype: 'checkboxfield',
	                                    flex: 1,
	                                    fieldLabel: 'Is Based on Location',
	                                    labelWidth:130
	                                },
	                                {
	                                    xtype: 'checkboxfield',
	                                    flex: 1,
	                                    fieldLabel: 'Is Credit FWT',
	                                }
	                            ]
	                        }
	                    ]
	                },
	                {
	                	xtype:'tbspacer',
	                	width:20
	                },
	                {
	                    xtype: 'fieldcontainer',
	                    layout: {
                            type: 'hbox',
                            align: 'stretchmax'
                        },
	                    items: [
	                        {
	                            xtype: 'fieldcontainer',
	                            fieldLabel: '',
	                            layout: {
	                                type: 'vbox',
//	                                align: 'stretchmax'
	                            },
	                            items: [
	                                {
	                                    xtype: 'combobox',
//	                                    flex: 0,
	                                    width: 300,
	                                    fieldLabel: 'Employee Type'
	                                },
	                                {
	                                	xtype: 'combobox',
	    	                            fieldLabel: 'Calc On',
	    							    bind : {
	    								    	store : '{calcOnList}'
	    							    },
	    							    valueField : 'calcOnValue',
	    							    displayField : 'calcOnDescription',
	    							    queryMode : 'local',
	    							    forceSelection : true,
	    							    name:'calcOn',
	                                    width: 280
	                                },
	                                {
	                                	xtype : 'combo',
	                            		fieldLabel : 'Country',
	                            		allowBlank : false,
	                            		forceSelection : true,
	                            		bind : {
	                            			store : '{countryList}'
	                            		},
	                            		valueField : 'iso',
	                            		displayField : 'name',
	                            		queryMode : 'local',
	                            		name : 'country',
	                                	width:280
	                                },
	                                {
	                                	xtype:'checkbox',
	                                	fieldLabel:'Is EOR Tax'
	                                }
	                            ]
	                        },
	                        {
	                            xtype: 'fieldcontainer',
	                            fieldLabel: '',
	                            layout: {
	                                type: 'vbox',
//	                                align: 'stretchmax'
	                            },
	                            items: [
	                                {
	                                    xtype: 'combobox',
//	                                    flex: 0,
	                                    width: 250,
	                                    labelAlign:'right',
	                                    labelWidth:150,
	                                    fieldLabel: 'Workers Comp'
	                                },
	                                {
	                                    xtype: 'combobox',
	                                    width: 250,
	                                    labelAlign:'right',
	                                    labelWidth:150,
	                                    fieldLabel: 'Exclude Workers Comp'
	                                },
	                                {
	                                	xtype : 'combo',
	                        			fieldLabel : 'State',
	                        			bind : {
	                        				store : '{stateList}'
	                        			},
	                        			listConfig : {
	                    					minWidth : 200
	                    				},
	                        			valueField : 'state',
	                        			displayField : 'name',
	                        			queryMode : 'local',
	                        			name : 'state',
	                        			name : 'locState',
	                        			allowBlank:false,
	                                	width:200,
	                                    labelAlign:'right',
	                                    labelWidth:150
	                                },
	                                {
	                                	xtype:'checkbox',
	                                	fieldLabel:'Is Billing Tax'
	                                }
	                            ]
	                        }
	                    ]
	                }
	            ]
	        },
	      //4th column ends
	       //5th column
	        {
	            xtype: 'fieldcontainer',
	           layout: {
	                type: 'hbox',
//	                align: 'stretch',
	                pack:'start'
	            },
	            items: [
	                {
	                    xtype: 'fieldcontainer',
	                    layout: {
	    	                type: 'hbox',
	    	                align: 'stretch',
	    	                pack:'start'
	    	            },
	                    items: [
	                        {
	                            xtype: 'fieldcontainer',
	                            layout: {
	                                type: 'vbox',
//	                                align: 'stretchmax'
	                            },
	                            items: [
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Min D'
	                                },
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Min W'
	                                },
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Min SM'
	                                },
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Min Q'
	                                },
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Min SA'
	                                }
	                            ]
	                        },
	                        {
	                        	xtype:'tbspacer',
	                        	width:20
	                        },
	                        {
	                            xtype: 'fieldcontainer',
	                            layout: {
	                                type: 'vbox',
	                                align: 'stretchmax'
	                            },
	                            items: [
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Base D'
	                                },
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Base W'
	                                },
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Base SM'
	                                },
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Base Q'
	                                },
	                                {
	                                    xtype: 'customnumberfield',
	                                    width:200,
	                                    fieldLabel: 'Wage Base SA'
	                                }
	                            ]
	                        }
	                    ]
	                },
	                
	                {
	                	xtype:'tbspacer',
	                	width:20
	                },
	                
	                {
                    xtype: 'fieldcontainer',
                    layout: {
    	                type: 'hbox',
    	                align: 'stretch',
    	                pack:'start'
    	            },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: {
                                type: 'vbox',
//                                align: 'stretchmax'
                            },
                            items: [
                                {
                                    xtype: 'displayfield'
                                },
                                {
                                    xtype: 'customnumberfield',
                                    width:200,
                                    fieldLabel: 'Wage Min BW'
                                },
                                {
                                    xtype: 'customnumberfield',
                                    width:200,
                                    fieldLabel: 'Wage Min M'
                                },
                                {
                                    xtype: 'displayfield'
                                },
                                {
                                    xtype: 'customnumberfield',
                                    width:200,
                                    fieldLabel: 'Wage Min A'
                                }
                            ]
                        },
                        {
                        	xtype:'tbspacer',
                        	width:20
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: {
                                type: 'vbox',
                                align: 'stretchmax'
                            },
                            items: [
                                {
                                    xtype: 'displayfield'
                                },
                                {
                                    xtype: 'customnumberfield',
                                    width:200,
                                    fieldLabel: 'Wage Base BW'
                                },
                                {
                                    xtype: 'customnumberfield',
                                    width:200,
                                    fieldLabel: 'Wage Base M'
                                },
                                {
                                    xtype: 'displayfield'
                                },
                                {
                                    xtype: 'customnumberfield',
                                    width:200,
                                    fieldLabel: 'Wage Base A'
                                }
                            ]
                        }
                    ]
                },
	                
	            ]
	        }, 
	       //5th Column ends
	        {
    			xtype : 'container',
    			layout : 'hbox',
    			padding : '5 5 0 0',
//    			anchor : '80%',
    			items : [ {
    				xtype : 'displayfield',
    				fieldLabel : 'Last updated By'
    			},
    			{
    				xtype : 'tbspacer',
    				width : 5
    			}, 
    			{
    				xtype : 'displayfield',
    				name : 'updateUser'
    			},
    			{
    				xtype : 'tbspacer',
    				width : 50
    			}, 
    			{
    				xtype : 'label',
    				text : ' @ '
    			}, {
    				xtype : 'tbspacer',
    				width : 5
    			}, {
    				xtype : 'displayfield',
    				fieldLabel : '',
    				name : 'updateDatetime'
    			} ]
    		}
	    ]
	
});