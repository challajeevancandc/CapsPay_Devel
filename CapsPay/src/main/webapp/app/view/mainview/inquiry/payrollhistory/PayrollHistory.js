/**
 * Main's inquiry - Payroll History view
 *
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistory', {
    extend : 'Ext.container.Container',
    xtype : 'inquiry-payrollhistory',
    title : 'Payroll History',
    requires : ['Ext.container.Container', 'CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistoryModel', 'CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistoryController', 'CapsPay.view.mainview.inquiry.payrollhistory.Earnings', 'CapsPay.view.mainview.inquiry.payrollhistory.Federal'],
    controller : 'inquiry-payrollhistory-viewctrl',
    viewModel : {
        type : 'inquiry-payrollhistory-viewmodel'
    },
    layout : {
        type : 'border',
        align : 'stretch',
        pack : 'start'
    },
    items : [{
        region : 'north',
        xtype : 'form',
        reference : 'northEmpSearchForm',
        layout : 'column',
        defaults : {
            width : '100%'
        },
        fieldDefaults : {
            labelSeparator : ''
        },
        bodyPadding : 5,
        split : true,
        items : [{
            columnWidth : 0.5,
            xtype : 'container',
            maxWidth : 450,
            items : [{
                xtype : 'fieldcontainer',
                layout : {
                    type : 'column',
                    pack : 'start'
                },
                items : [{
                    columnWidth : .02,
                    xtype : 'combo',
                    selectOnFocus : true,
                    valueField : 'searchType',
                    displayField : 'searchBy',
                    reference : 'empSearchCombo',
                    value : 'SSN',
                    queryMode : 'local',
                    forceSelection : true,
                    listConfig : {
                        minWidth : 300
                    },
                    bind : {
                        store : '{eorEmployeeSearchComboList}'
                    },
                    name : '',
                    listeners : {
                        change : 'onEmpSearchComboSelect'
                    }
                }, {
                    columnWidth : .01,
                    xtype : 'textfield',
                    margin : '0 0 0 10',
                    reference : 'txtSSN',
                    width : '100%',
                    maxWidth : 100,
                    name : 'ssn',
                    maskType : 'ssn',
                    maskRe : /[+0-9]/,
                    listeners : {
                        specialkey : 'onEnterKeyPressed'
                    }
                }, {
                    columnWidth : .01,
                    xtype : 'customtextfield',
                    margin : '0 0 0 10',
                    reference : 'txtEmployee',
                    hidden : true,
                    width : '100%',
                    maxWidth : 100,
                    name : '',
                    listeners : {
                        specialkey : 'onEnterKeyPressed'
                    }
                }, {
                    columnWidth : .01,
                    xtype : 'customtextfield',
                    margin : '0 0 0 10',
                    reference : 'txtEmployee1',
                    hidden : true,
                    width : '100%',
                    maxWidth : 100,
                    name : '',
                    listeners : {
                        specialkey : 'onEnterKeyPressed'
                    }
                }, {
                    xtype : 'hiddenfield',
                    margin : '0 0 0 10',
                    reference : 'txtEorEmployeeId',
                    width : '100%',
                    maxWidth : 100,
                    name : 'eorEmployeeId'
                }]
            }, {
                xtype : 'fieldcontainer',
                layout : {
                    type : 'hbox',
                    pack : 'start'
                },
                items : [{
                    xtype : 'customtextfield',
                    width : 200,
                    //width : '50%',
                    labelWidth : 80,
                    fieldLabel : 'Check #',
                    reference : 'checkNum',
                    name : 'checkNumber',
                    listeners : {
                        specialkey : 'onEnterClick'
                    }
                }, {
                    xtype : 'button',
                    text : 'W4 Info',
                    margin : '0 0 0 10',
                    handler : 'onW4InfoBtnClick'
                }, {
                    xtype : 'button',
                    text : 'EFT Info',
                    margin : '0 0 0 10',
                    handler : 'onEFTInfoBtnClick'
                }, {
                    xtype : 'button',
                    text : 'Clear',
                    margin : '0 0 0 10',
                    handler : 'onClearBtnClick'
                }]
            }, {
                xtype : 'fieldcontainer',
                layout : 'hbox',
                fieldLabel : 'Check Date',
                labelWidth : 80,
                cls : 'fieldContainerCls',
                defaults : {
                    labelSeparator : '',
                    labelAlign : 'top'
                },
                items : [{
                    xtype : 'checkbox',
                    fieldLabel : 'All',
                    reference : 'chkAll',
                    inputValue : 1,
                    uncheckedValue : 0,
                    name : 'isAllCheckDates',
                    checked : true
                }, {
                    xtype : 'datefield',
                    fieldLabel : 'From',
                    value : new Date(),
                    margin : '0 0 0 10',
                    width : 100,
                    name : 'checkDateFrom',
                    bind : {
                        disabled : '{chkAll.checked}'
                    },
                    listeners : {
                        specialkey : 'onEnterClick'
                    }
                }, {
                    xtype : 'datefield',
                    fieldLabel : 'To',
                    value : new Date(),
                    margin : '0 0 0 10',
                    width : 100,
                    name : 'checkDateTo',
                    bind : {
                        disabled : '{chkAll.checked}'
                    },
                    listeners : {
                        specialkey : 'onEnterClick'
                    }
                }]
            }]
        }, {
            columnWidth : 0.5,
            xtype : 'container',
            items : [{
                xtype : 'container',
                layout : 'column',
                items : [{
                    columnWidth : 0.8,
                    xtype : 'container',
                    defaults : {
                        labelWidth : 120
                    },
                    items : [{
                        xtype : 'displayfield',
                        fieldLabel : 'Current Employee:',
                        reference : 'dspCurrentEmployee'
                    }, {
                        xtype : 'displayfield',
                        fieldLabel : 'Current Corporation:',
                        reference : 'dspCurrentCorporation'
                    }]
                }, {
                    columnWidth : 0.2,
                    xtype : 'container',
                    items : [{
                        xtype : 'button',
                        text : 'Check Inquiry',
                        handler : 'onCheckInquiryBtnClick'
                    }]
                }]
            }, {
                xtype : 'radiogroup',
                defaultType : 'radiofield',
                cls : 'empCheckRadio',
                margin : '0 0 0 -3',
                width : '100%',
                defaults : {
                    width : 40,
                    margin : '0 0 0 10'
                },
                layout : 'hbox',
                items : [{
                    xtype : 'combo',
                    selectOnFocus : true,
                    fieldLabel : 'Tax Year',
                    reference : 'cmbTaxYear',
                    queryMode : 'local',
                    width : 200,
                    margin : '0 0 0 0',
                    valueField : 'yearId',
                    displayField : 'yearValue',
                    value : Helper.CURRENT_YEAR,
                    bind : {
                        store : '{taxYearList}'
                    },
                    name : 'yearId',
                    listeners : {
                        select : 'onDataSelect'
                    }
                }, {
                    boxLabel : 'YTD',
                    name : 'taxCalPeriod',
                    inputValue : 5,
                    maxWidth : 50,
                    checked : true
                }, {
                    xtype : 'displayfield',
                    width : null,
                    labelWidth : 26,
                    fieldLabel : '  QTR:'
                }, {
                    boxLabel : '1st',
                    name : 'taxCalPeriod',
                    inputValue : 1
                }, {
                    boxLabel : '2nd',
                    name : 'taxCalPeriod',
                    inputValue : 2,
                    margin : '0 0 0 10'
                }, {
                    boxLabel : '3rd',
                    name : 'taxCalPeriod',
                    inputValue : 3
                }, {
                    boxLabel : '4th',
                    name : 'taxCalPeriod',
                    inputValue : 4
                }],
                listeners : {
                    change : 'onDataSelect'
                }
            }]
        }]
    }, {
        xtype : 'form',
        region : 'center',
        scrollable : true,
        border : false,
        layout : {
            type : 'hbox',
            pack : 'start'
        },
        items : [{
            xtype : 'inquiry-payrollhistory-earnings',
            reference : 'earningsForm',
            flex : 1,
            maxWidth : 280
        }, {
            xtype : 'inquiry-payrollhistory-federal',
            reference : 'federalForm',
            flex : 1.2,
            margin : '0 10 0 10',
            maxWidth : 280
        }, {
            xtype : 'container',
            flex : 2.5,
            layout : {
                type : 'vbox',
                align : 'stretch',
                pack : 'start'
            },
            items : [{
                xtype : 'grid',
                reference : 'stateTaxGrid',
                region : 'center',
                flex : 1,
                minHeight : 150,
                title : 'State',
                columns : [{
                    text : 'State',
                    minWidth : 50,
                    dataIndex : 'state'
                }, {
                    text : 'Suta Taxable',
                    minWidth : 100,
                    dataIndex : 'sutaTaxableGross',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }, {
                    text : 'Suta ER',
                    minWidth : 100,
                    dataIndex : 'sutaWh',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }, {
                    text : 'State Taxable',
                    minWidth : 100,
                    dataIndex : 'stateTaxableGross',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }, {
                    text : 'State W/H',
                    minWidth : 100,
                    dataIndex : 'stateWh',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }, {
                    text : 'SDI Taxable',
                    minWidth : 100,
                    dataIndex : 'stateSDIGross',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }, {
                    text : 'SDI W/H',
                    minWidth : 70,
                    flex : 1,
                    dataIndex : 'stateSDIWh',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }, {
                    text : 'PFL W/H',
                    minWidth : 70,
                    flex : 1,
                    dataIndex : 'pflWh',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }],
                bind : {
                    store : '{stateTaxList}'
                }
            }, {
                xtype : 'grid',
                reference : 'localTaxGrid',
                region : 'south',
                flex : 1,
                minHeight : 140,
                title : 'Local',
                margin : '10 0 0 0',
                columns : [{
                    text : 'Local Code',
                    minWidth : 120,
                    dataIndex : 'localCode'
                }, {
                    text : 'Local Taxable',
                    minWidth : 120,
                    flex : 1,
                    dataIndex : 'localGross',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }, {
                    text : 'Local W/H',
                    minWidth : 100,
                    dataIndex : 'localWh',
                    renderer : Ext.util.Format.numberRenderer('0.00')
                }],
                bind : {
                    store : '{localTaxList}'
                }
            },
                // CPY-3934: Canada Province Tax Grid
                {
                    xtype : 'grid',
                    reference : 'canadaProvinceTaxGrid',
                    region : 'south',
                    flex : 1,
                    minHeight : 100,
                    title : 'Canada Province',
                    margin : '10 0 0 0',
                    columns : [{
                        text : 'Provincial Tax Code',
                        minWidth : 130,
                        dataIndex : 'province'
                    }, {
                        text : 'Provincial Taxable',
                        minWidth : 120,
                        flex : 1,
                        dataIndex : 'provinceTaxableGross',
                        renderer : Ext.util.Format.numberRenderer('0.00')
                    }, {
                        text : 'Provincial Tax',
                        minWidth : 100,
                        dataIndex : 'provinceWH',
                        renderer : Ext.util.Format.numberRenderer('0.00')
                    }],
                    bind : {
                        store : '{canadaProvinceTaxList}'
                    }
                }]
        }]
    }, {
        region : 'south',
        xtype : 'grid',
        reference : 'deductionGrid',
        split : true,
        collapsible : true,
        hideCollapseTool : true,
        header : false,
        flex : 1,
        maxHeight : 250,
        columns : [{
            xtype : 'rownumberer',
            minWidth : 40
        }, {
            text : 'Deduction Code',
            dataIndex : 'deductionCode',
            minWidth : 120
        }, {
            text : 'Short Desc',
            dataIndex : 'shortDescription',
            flex : 1,
            minWidth : 200
        }, {
            text : 'Type',
            dataIndex : 'type',
            minWidth : 50
        }, {
            text : 'Amt/Pct/Rate',
            dataIndex : 'amount',
            minWidth : 100,
            renderer : Ext.util.Format.numberRenderer('0.00')
        }, {
            text : 'Total',
            dataIndex : 'total',
            minWidth : 100,
            renderer : Ext.util.Format.numberRenderer('0.00')
        }, {
            text : 'Min YTD Gross',
            dataIndex : 'minimumYtdGross',
            minWidth : 120,
            renderer : Ext.util.Format.numberRenderer('0.00')
        }, {
            text : 'Max YTD Gross',
            dataIndex : 'maximumYtdGross',
            minWidth : 120,
            renderer : Ext.util.Format.numberRenderer('0.00')
        }, {
            text : 'Deduction Limit',
            dataIndex : 'deductionLimit',
            minWidth : 120
        }, {
            text : 'Max Check Deduction',
            dataIndex : 'maximumCheckDeduction',
            minWidth : 150,
            renderer : Ext.util.Format.numberRenderer('0.00')
        }, {
            text : 'Vendor #',
            dataIndex : 'vendorNumber',
            minWidth : 100
        }],
        bind : {
            store : '{taxDeductionList}'
        }
    }],
    listeners : {
        afterrender : 'onPayrollHistoryRender'
    }
});