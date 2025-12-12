Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrual', {
    extend: 'CapsPay.view.common.CustomForm',
    xtype: 'rules-vacationaccrual',
    title: 'Vacation Accrual',
    requires: ['CapsPay.view.common.CustomForm', 'CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', 'CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel','CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualForm'],
    controller: 'rules-vacationaccrual-viewctrl',
    viewModel: {
        type: 'rules-vacationaccrual-viewmodel'
    },
    bodyPadding: '0 0 0 0',
    reference: 'vacationAccrual',
    isDeleteBtn: false,
    isClearBtn : false,
    isSaveBtn : false,
    isRefreshBtn : false,
    layout: {
        type: 'anchor',
    },
    items: [{
        Height: '80%',
        region: 'north',
        xtype: 'form',
        reference: 'northEmpSearchForm',
        layout: 'column',
        defaults: {
            width: '100%'
        },
        fieldDefaults: {
            labelSeparator: ''
        },
        bodyPadding: '0 0 5 10',
        split: true,
        items: [{
            columnWidth: 1.0,
            xtype: 'container',
            layout: {
                type: 'hbox',
                pack: 'start'
            },
            maxWidth: 540,
            items: [{
                columnWidth: 1.76,
                //frame: true,
                height: 295,
                xtype: 'form',
                margin: '0 0 0 35',
                maxWidth: 520,
                layout: {
                    type: 'vbox',
                    align: 'stretch',
                    pack: 'start'
                },
                items: [{
                    xtype: 'fieldcontainer',
                    margin: '10 0 0 0',
                    maxHeight: 30,
                    layout: {
                        type: 'column',
                        pack: 'start'
                    },
                    items: [{
                        xtype: 'customnumberfield',
                        name: 'waitPeriod',
                        hideTrigger: true,
                        margin: '0 0 0 10',
                        width: 127,
                        labelWidth: 70,
                        fieldLabel: 'Wait Period',
                        reference: 'waitPeriod',
                        flex: 1,
                        allowDecimals: false,
                        allowExponential: false,
                        value: '0',
                        minValue: 0,
                        allowNegative: false,
                        maxValue: 9999,
                        decimalPrecision: 0
                    }, {
                        xtype: 'displayfield',
                        hideTrigger: true,
                        margin: '0 0 0 10',
                        width: 190,
                        labelWidth: 120,
                        fieldLabel: 'Base Hour Per Year',
                        flex: 1,
                        defaultValue: 2080,
                        name: 'baseHourPerYear',
                        reference: 'baseHourPerYear'
                    }, {
                        xtype: 'checkbox',
                        labelWidth: 60,
                        width: '340',
                        margin: '0 0 25 -38',
                        labelAlign: 'right',
                        fieldLabel: 'Active',
                        checked: true,
                        name: 'isActive',
                        inputValue: 1,
                        uncheckedValue: 0,
                        reference: 'isActive'
                    },{
                        xtype: 'checkbox',
                        labelWidth: 60,
                        width: '340',
                        margin: '0 0 0 29',
                        labelAlign: 'right',
                        fieldLabel: 'Override',
                        checked: false,
                        name: 'isOverride',
                        inputValue: 1,
                        uncheckedValue: 0,
                        reference: 'isOverride',
                        hidden: true,
                        listeners : {
                            change : 'onOverrideChange'
                        }
                    }]
                }, {
                    columnWidth: 1.76,
                    xtype: 'container',
                    margin: '0 0 0 -50',
                    maxWidth: 530,
                    layout: {
                        type: 'vbox',
                        align: 'stretch',
                        pack: 'start'
                    },
                    items: [{
                        xtype: 'form',
                        border: false,
                        width: 700,
                        layout: 'hbox',
                        margin: '0 0 0 50',
                        reference: 'vacationAccuralForm',
                        defaults: {
                            labelSeparator: ''
                        },
                        layout: {
                            type: 'column',
                            pack: 'start'
                        },
                        items: [{
                            margin: '0 0 0 68',
                            width: 50,
                            labelWidth: 100,
                            xtype: 'label',
                            html: 'Duration in days',
                            flex: 1
                        }, {
                            margin: '0 0 0 35',
                            width: 76,
                            labelWidth: 100,
                            xtype: 'label',
                            html: 'Accrual Hours per year',
                            flex: 1
                        }, {
                            margin: '0 0 0 10',
                            width: 75,
                            labelWidth: 100,
                            xtype: 'label',
                            html: 'Max Accrual Hours',
                            flex: 1
                        },
                            {
                                margin: '0 0 0 10',
                                width: 75,
                                labelWidth: 100,
                                xtype: 'label',
                                html: 'Accrual Rate',
                                flex: 1
                            },{
                                margin: '0 -4 0 10',
                                width: 75,
                                labelWidth: 100,
                                xtype: 'label',
                                html: 'Override Accrual Rate',
                                flex: 1,
                                hidden: true
                            }]
                    },
                        {
                            xtype: 'form',
                            border: false,
                            style: 'padding-top : 10px;',
                            layout: 'hbox',
                            margin: '0 0 0 50',
                            reference: 'Band1Form',
                            defaults: {
                                labelSeparator: ''
                            },
                            items: [{
                                xtype: 'displayfield',
                                fieldLabel: 'Band 1',
                                labelWidth: 100,
                                margin: '0 0 0 10'
                            }, {
                                xtype: 'customnumberfield',
                                hidden: true,
                                name: 'vacationAccrualId'
                            }, {
                                width: 76,
                                xtype: 'customnumberfield',
                                name: 'band1Duration',
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                margin: '0 0 0 -50',
                                allowDecimals: false,
                                allowExponential: false,
                                hideTrigger: true,
                                keyNavEnabled: false,
                                maxValue: 9999,
                                decimalPrecision: 0
                            }, {
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'customnumberfield',
                                hideTrigger: true,
                                name: 'band1AccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                maxValue: 9999,
                                decimalPrecision: 0,
                                listeners: {
                                    change: 'onBand1AccrualHoursChange'
                                }
                            }, {
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band1MaxAccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                hideTrigger: true,
                                referene: 'band1MaxAccrualHours',
                                maxValue: 9999,
                                decimalPrecision: 0
                            }, {
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'displayfield',
                                name: 'band1AccrualRate',
                                hideTrigger: true,
                                allowNegative: false,
                                allowDecimals: false,
                                allowExponential: false,
                                value: 0,
                                minValue: 0, // prevents negative numbers
                                referene: 'band1AccrualRate',
                                decimalPrecision: 6,
                                defaultValue: 0.000000
                            },{
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band1OverrideAccrualRate',
                                //allowDecimals: false,
                                //allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                hideTrigger: true,
                                referene: 'band1OverrideAccrualRate',
                                maxValue: 9999,
                                decimalPrecision: 6,
                                hidden: true
                            }]
                        },
                        {
                            xtype: 'form',
                            style: 'padding-top : 10px;',
                            border: false,
                            layout: 'hbox',
                            margin: '0 0 0 50',
                            reference: 'Band2Form',
                            defaults: {
                                labelSeparator: ''
                            },
                            items: [{
                                xtype: 'displayfield',
                                fieldLabel: 'Band 2 ',
                                labelWidth: 100,
                                margin: '0 0 0 10'
                            }, {
                                xtype: 'customnumberfield',
                                hidden: true,
                                name: 'vacationAccrualId'
                            }, {
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band2Duration',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                hideTrigger: true,
                                margin: '0 0 0 -50',
                                maxValue: 9999,
                                decimalPrecision: 0
                            }, {
                                margin: '0 0 0 10',
                                width: 76,
                                xtype: 'customnumberfield',
                                name: 'band2AccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                hideTrigger: true,
                                maxValue: 9999,
                                decimalPrecision: 0,
                                listeners: {
                                    change: 'onBand2AccrualHoursChange'
                                }
                            }, {
                                margin: '0 0 0 9',
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band2MaxAccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                referene: 'band2MaxAccrualHours',
                                hideTrigger: true,
                                allowNegative: false,
                                maxValue: 9999,
                                decimalPrecision: 0
                            },
                                {
                                    margin: '0 0 0 10',
                                    width: 75,
                                    xtype: 'displayfield',
                                    name: 'band2AccrualRate',
                                    hideTrigger: true,
                                    referene: 'band2AccrualRate',
                                    allowDecimals: false,
                                    allowExponential: false,
                                    value: 0,
                                    minValue: 0, // prevents negative numbers
                                    allowNegative: false,
                                    decimalPrecision: 6
                                },{
                                    margin: '0 0 0 10',
                                    width: 75,
                                    xtype: 'customnumberfield',
                                    name: 'band2OverrideAccrualRate',
                                    //allowDecimals: false,
                                    //allowExponential: false,
                                    value: '0',
                                    minValue: 0, // prevents negative numbers
                                    allowNegative: false,
                                    hideTrigger: true,
                                    referene: 'band2OverrideAccrualRate',
                                    maxValue: 9999,
                                    decimalPrecision: 6,
                                    hidden: true
                                }]
                        },
                        {
                            xtype: 'form',
                            border: false,
                            style: 'padding-top : 10px;',
                            layout: 'hbox',
                            margin: '0 0 0 50',
                            reference: 'Band3Form',
                            defaults: {
                                labelSeparator: ''
                            },
                            items: [{
                                xtype: 'displayfield',
                                fieldLabel: 'Band 3 ',
                                labelWidth: 100,
                                margin: '0 0 0 10'
                            }, {
                                xtype: 'customnumberfield',
                                hidden: true,
                                name: 'vacationAccrualId'
                            }, {
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band3Duration',
                                hideTrigger: true,
                                margin: '0 0 0 -50',
                                allowNegative: false,
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0,
                                maxValue: 9999,
                                decimalPrecision: 0
                            }, {
                                margin: '0 0 0 10',
                                width: 76,
                                xtype: 'customnumberfield',
                                name: 'band3AccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0,
                                maxValue: 9999,
                                allowNegative: false,
                                hideTrigger: true,
                                decimalPrecision: 0,
                                listeners: {
                                    change: 'onBand3AccrualHoursChange'
                                }
                            }, {
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band3MaxAccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0,
                                maxValue: 9999,
                                allowNegative: false,
                                referene: 'band3MaxAccrualHours',
                                hideTrigger: true,
                                decimalPrecision: 0
                            },
                                {
                                    margin: '0 0 0 10',
                                    width: 75,
                                    xtype: 'displayfield',
                                    name: 'band3AccrualRate',
                                    hideTrigger: true,
                                    allowDecimals: false,
                                    allowExponential: false,
                                    value: 0,
                                    minValue: 0, // prevents negative numbers
                                    referene: 'band3AccrualRate',
                                    decimalPrecision: 6,
                                    allowNegative: false
                                },{
                                    margin: '0 0 0 10',
                                    width: 75,
                                    xtype: 'customnumberfield',
                                    name: 'band3OverrideAccrualRate',
                                    //allowDecimals: false,
                                    //allowExponential: false,
                                    value: '0',
                                    minValue: 0, // prevents negative numbers
                                    allowNegative: false,
                                    hideTrigger: true,
                                    referene: 'band3OverrideAccrualRate',
                                    maxValue: 9999,
                                    decimalPrecision: 6,
                                    hidden: true
                                }]
                        }, {
                            xtype: 'form',
                            border: false,
                            style: 'padding-top : 10px;',
                            layout: 'hbox',
                            align: 'center',
                            margin: '0 0 0 50',
                            reference: 'Band4Form',
                            defaults: {
                                labelSeparator: ''
                            },
                            items: [{
                                xtype: 'displayfield',
                                fieldLabel: 'Band 4 ',
                                labelWidth: 100,
                                margin: '0 0 0 10'
                            }, {
                                xtype: 'customnumberfield',
                                hidden: true,
                                name: 'vacationAccrualId'
                            }, {
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band4Duration',
                                hideTrigger: true,
                                margin: '0 0 0 -50',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                maxValue: 9999,
                                decimalPrecision: 0
                            }, {
                                margin: '0 0 0 10',
                                width: 76,
                                xtype: 'customnumberfield',
                                name: 'band4AccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                hideTrigger: true,
                                allowNegative: false,
                                maxValue: 9999,
                                decimalPrecision: 0,
                                listeners: {
                                    change: 'onBand4AccrualHoursChange'
                                }
                            }, {
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band4MaxAccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                maxValue: 9999,
                                referene: 'band4MaxAccrualHours',
                                hideTrigger: true,
                                decimalPrecision: 0
                            },
                                {
                                    margin: '0 0 0 10',
                                    width: 75,
                                    xtype: 'displayfield',
                                    name: 'band4AccrualRate',
                                    hideTrigger: true,
                                    referene: 'band4AccrualRate',
                                    allowNegative: false,
                                    decimalPrecision: 6,
                                    allowDecimals: false,
                                    allowExponential: false,
                                    value: 0,
                                    minValue: 0
                                },{
                                    margin: '0 0 0 10',
                                    width: 75,
                                    xtype: 'customnumberfield',
                                    name: 'band4OverrideAccrualRate',
                                    //allowDecimals: false,
                                    //allowExponential: false,
                                    value: '0',
                                    minValue: 0, // prevents negative numbers
                                    allowNegative: false,
                                    hideTrigger: true,
                                    referene: 'band4OverrideAccrualRate',
                                    maxValue: 9999,
                                    decimalPrecision: 6,
                                    hidden: true
                                }]
                        }, {
                            xtype: 'form',
                            border: false,
                            style: 'padding-top : 10px;',
                            layout: 'hbox',
                            align: 'center',
                            margin: '0 0 0 50',
                            reference: 'Band5Form',
                            defaults: {
                                labelSeparator: ''
                            },
                            items: [{
                                xtype: 'displayfield',
                                fieldLabel: 'Band 5 ',
                                labelWidth: 100,
                                margin: '0 0 0 10'
                            }, {
                                xtype: 'customnumberfield',
                                hidden: true,
                                name: 'vacationAccrualId'
                            }, {
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band5Duration',
                                hideTrigger: true,
                                margin: '0 0 0 -50',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                maxValue: 9999,
                                decimalPrecision: 0
                            }, {
                                margin: '0 0 0 10',
                                width: 76,
                                xtype: 'customnumberfield',
                                name: 'band5AccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                hideTrigger: true,
                                allowNegative: false,
                                maxValue: 9999,
                                decimalPrecision: 0,
                                listeners: {
                                    change: 'onBand5AccrualHoursChange'
                                }
                            }, {
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band5MaxAccrualHours',
                                allowDecimals: false,
                                allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                maxValue: 9999,
                                referene: 'band5MaxAccrualHours',
                                hideTrigger: true,
                                decimalPrecision: 0
                            },
                            {
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'displayfield',
                                name: 'band5AccrualRate',
                                hideTrigger: true,
                                referene: 'band5AccrualRate',
                                allowNegative: false,
                                decimalPrecision: 6,
                                allowDecimals: false,
                                allowExponential: false,
                                value: 0,
                                minValue: 0
                            },{
                                margin: '0 0 0 10',
                                width: 75,
                                xtype: 'customnumberfield',
                                name: 'band5OverrideAccrualRate',
                                //allowDecimals: false,
                                //allowExponential: false,
                                value: '0',
                                minValue: 0, // prevents negative numbers
                                allowNegative: false,
                                hideTrigger: true,
                                referene: 'band5OverrideAccrualRate',
                                maxValue: 9999,
                                decimalPrecision: 6,
                                hidden: true
                            }]
                        }, {
                            columnWidth: 1.76,
                            xtype: 'container',
                            margin: '5 0 0 35',
                            maxWidth: 530,
                            layout: {
                                type: 'vbox',
                                align: 'stretch',
                                pack: 'start'
                            },
                            items: [{
                                xtype: 'fieldcontainer',
                                border: false,
                                layout: {
                                    type: 'column',
                                    pack: 'start'
                                },
                                items: [{
                                    xtype: 'button',
                                    text: 'Save',
                                    margin: '0 0 0 10',
                                    reference: 'btnSave',
                                    handler: 'onSaveBtnClick'
                                },{
                                    xtype: 'button',
                                    text: 'Delete',
                                    margin: '0 0 0 10',
                                    reference: 'btnDelete',
                                    handler: 'onDeleteBtnClick'
                                },{
                                    xtype: 'button',
                                    text: 'Refresh',
                                    margin: '0 0 0 10',
                                    reference: 'btnRefresh',
                                    handler: 'onRefreshBtnClick'
                                },{
                                    xtype: 'button',
                                    text: 'Clear',
                                    margin: '0 0 0 10',
                                    reference: 'btnClear',
                                    handler: 'onClearBtnClick'
                                }]
                            }]
                        },
                        {
                            columnWidth: 1.76,
                            xtype: 'container',
                            margin: '0 0 0 10',
                            maxWidth: 530,
                            layout: {
                                type: 'vbox',
                                align: 'stretch',
                                pack: 'start'
                            },
                            items: [{
                                xtype: 'fieldcontainer',
                                border: false,
                                layout: {
                                    type: 'column',
                                    pack: 'start'
                                },
                                items: [{
                                    xtype: 'displayfield',
                                    fieldLabel: 'Last updated By',
                                    labelWidth: 100,
                                    name: 'updateUser',
                                    margin: '0 0 0 47',
                                    flex: 1,
                                    reference: 'updateUser'
                                }, {
                                    xtype: 'displayfield',
                                    fieldLabel: '@',
                                    labelWidth: 20,
                                    name: 'updateDatetime',
                                    margin: '0 0 0 20',
                                    flex: 1,
                                    reference: 'updateDatetime'
                                }]
                            }]
                        }]
                }]
            }]
        },{
            xtype: 'container',
            layout: 'vbox',
            width: 2,
            height: 295,
            margin: '6 0 0 20',
            style: 'background-color: #2488AF;'
        },{
            columnWidth: 0.5,
            xtype: 'container',
            items: [{
                xtype: 'form',
                width: 520,
                // frame: true,
                height: 295,
                reference: 'vacationEmpSearchForm',
                items: [{
                    xtype: 'customtextfield',
                    fieldLabel: 'SSN',
                    width: 210,
                    labelWidth: 100,
                    allowBlank: false,
                    name: 'ssn',
                    reference: 'txtSSN',
                    maskRe: /[+0-9]/,
                    maskType: 'ssn',
                    margin: '10 0 0 70',
                    listeners: {
                        specialkey: 'onEnterKeyPressed'
                    }
                },{
                    xtype: 'customnumberfield',
                    hidden: true,
                    name: 'eorEmployeeId',
                    reference: 'eorEmployeeId',
                }, {
                    xtype: 'customtextfield',
                    fieldLabel: 'Last Name',
                    labelSeparator: '',
                    labelWidth: 100,
                    margin: '0 0 0 70',
                    flex: 2,
                    reference: 'txtLastName',
                    fieldCls: 'displayfield-crew',
                    readOnly: true,
                    style: 'padding-top : 7px;',
                    maxLength: 45,
                    width: 275
                }, {
                    columnWidth: 0.5,
                    xtype: 'container',
                    margin: '0 0 0 0',
                    layout: {
                        type: 'hbox',
                        align: 'stretch'
                    },
                    items:[{
                        xtype: 'customtextfield',
                        selectOnFocus: true,
                        fieldLabel: 'First Name',
                        labelSeparator: '',
                        labelWidth: 100,
                        margin: '0 0 0 69',
                        reference: 'txtFirstName',
                        readOnly: true,
                        fieldCls: 'displayfield-crew',
                        style: 'padding-top : 7px;',
                        maxLength: 45,
                        width: 275
                    }, {
                        xtype: 'checkbox',
                        fieldLabel: 'Per Pay Period',
                        width: 120,
                        margin: '10 0 0 10',
                        labelWidth: 90,
                        inputValue: 1,
                        uncheckedValue: 0,
                        name: 'isPerPayPeriod',
                        reference: 'isPerPayPeriod',
                        listeners: {
                            change: 'onPerPayPeriodChange'
                        },
                        checked: false
                    }]
                }, {
                    columnWidth: 1.76,
                    xtype: 'container',
                    margin: '0 0 0 0',
                    //maxWidth: 550,
                    layout: {
                        type: 'hbox',
                        align: 'stretch'
                    },
                    items:[{
                        xtype: 'customtextfield',
                        selectOnFocus: true,
                        labelSeparator: '',
                        fieldLabel: 'Employee Type',
                        readOnly: true,
                        margin: '0 0 0 68',
                        labelWidth: 100,
                        reference: 'txtEmployeeType',
                        fieldCls: 'displayfield-crew',
                        style: 'padding-top : 7px;',
                        maxLength: 45,
                        width: 275
                    }, {
                        xtype: 'customnumberfield',
                        fieldLabel: 'Flat Units',
                        reference: 'flatUnits',
                        name: 'flatUnits',
                        labelWidth: 60,
                        width: 167,
                        margin: '10 0 0 10',
                        decimalPrecision: 2,
                        minValue: 0,
                        maxValue: 99,
                        maxLength: 5,
                        disabled: true,
                        allowBlank: false,
                        value: null
                    }]
                },{
                    xtype: 'datefield',
                    maxWidth: 215,
                    fieldLabel: 'Hire Date',
                    labelWidth: 100,
                    margin: '0 0 0 68',
                    flex: 2,
                    reference: 'txtHireDate',
                    format: Helper.getDefaultDateFormat(),
                    style: 'padding-top : 7px;',
                    allowBlank: false,
                    maxValue: new Date()
                },{
                    columnWidth: 0.5,
                    xtype: 'container',
                    margin: '0 0 0 0',
                    maxWidth: 520,
                    Height: 30,
                    layout: {
                        type: 'hbox',
                        align: 'stretch'
                    },
                    items:[{
                        xtype: 'checkbox',
                        fieldLabel: 'Exclude from Calculation',
                        margin: '0 0 0 68',
                        checked: 0,
                        uncheckedValue: 1,
                        handler: 'onExcludeFromCalculation',
                        reference: 'isExcludeFromCalculation',
                        style: 'padding-top : 7px;',
                        labelWidth: 150
                    }, {
                        xtype: 'checkbox',
                        width: 100,
                        margin: '7 0 0 20',
                        // inputValue: 0,
                        labelWidth: 70,
                        inputValue: 1,
                        fieldLabel: 'Front Load',
                        reference: 'isFrontLoaded',
                        handler: 'onIsFrontLoadChange',
                        defaultValue: 0,
                    },{
                        xtype: 'numberfield',
                        fieldLabel: 'Front Load Hours',
                        reference: 'frontLoadHours',
                        maxHeight: 23,
                        allowDecimals: true,
                        width: 170,
                        margin: '7 0 0 5',
                        hideTrigger : true,
                        keyNavEnabled : false,
                        mouseWheelEnabled : false,
                        forcePrecision : true,
                        maxValue: 999.9999,
                        decimalPrecision : 4,
                        defaultValue: 0.0000,
                        disabled: true,
                        listeners: {
                            change: 'onFrontLoadHoursChange',
                            specialkey: function (field, e) {
                                if (e.getKey() === Ext.EventObject.BACKSPACE || e.getKey() === Ext.EventObject.DELETE) {
                                    field.fireEvent('change', field, field.getValue());
                                }
                            }
                        }
                    }, {
                        xtype: 'hiddenfield',
                        name: 'vacationAccrualEmployeeId',
                        reference: 'vacationAccrualEmployeeId'
                    }]
                }, {
                    columnWidth: 0.5,
                    xtype: 'container',
                    items: [{
                        xtype: 'button',
                        text: 'Add to Employee',
                        margin: '11 0 0 69',
                        reference: 'btnAddToEmployee',
                        handler: 'onAddToEmployeeBtnClick'
                    }, {
                        xtype: 'button',
                        text: 'Clear',
                        margin: '11 0 0 11',
                        reference: 'btnClear',
                        handler: 'onEmployeeClearBtnClick'
                    }]
                },{
                    columnWidth: 1.76,
                    xtype: 'container',
                    margin: '5 0 0 10',
                    maxWidth: 530,
                    layout: {
                        type: 'vbox',
                        align: 'stretch',
                        pack: 'start'
                    },
                    items: [{
                        xtype: 'fieldcontainer',
                        border: false,
                        layout: {
                            type: 'column',
                            pack: 'start'
                        },
                        items: [{
                            xtype: 'displayfield',
                            fieldLabel: 'Last updated By',
                            labelWidth: 100,
                            name: 'updateUser',
                            margin: '0 0 0 47',
                            flex: 1,
                            reference: 'employeeUpdateUser'
                        }, {
                            xtype: 'displayfield',
                            fieldLabel: '@',
                            labelWidth: 20,
                            name: 'updateDatetime',
                            margin: '0 0 0 20',
                            flex: 1,
                            reference: 'employeeUpdateDatetime'
                        }]
                    }]
                }]
            }]
        }]
    },{
        xtype: 'rules-vacationaccrualForm',
        region : 'south',
        Height: '30%',
        margin: '10 0 0 0',
        flex : 1,
        split : true,
        resizable : false,
        expanded : true,
        header : false,
        reference : 'vacationForm'
    }]
});