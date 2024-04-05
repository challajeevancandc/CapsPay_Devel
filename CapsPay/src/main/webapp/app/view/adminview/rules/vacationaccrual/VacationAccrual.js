

Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrual', {
    extend : 'CapsPay.view.common.CustomForm',
    xtype : 'rules-vacationaccrual',
    title : 'Vacation Accrual',
    requires : ['CapsPay.view.common.CustomForm','CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController'],
    controller : 'rules-vacationaccrual-viewctrl',
    viewModel : {
        type : 'rules-vacationaccrual-viewmodel'
    },
    bodyPadding : '15 0 5 10',
    reference : 'vacationAccrual',
    itemId: 'vacationAccrualId',
    isDeleteBtn : true,
    autoScroll : true,
    layout : {
        type : 'anchor',

    },
    fieldDefaults : {
        labelSeparator : '',
        fieldSeparator : ''
    },
    items : [{
        xtype : 'numberfield',
        name : 'waitPeriod',
        hideTrigger : true,
        labelWidth : 40,
        width : 110,
        margin : '0 0 0 10',
        fieldLabel : 'Wait Period',
        reference : 'waitPeriod',
        flex : 1
    },{
        xtype : 'form',
        border : false,
        layout : {
            type : 'vbox',
            align : 'stretch'
        },
        items : [{
            xtype : 'form',
            border : false,
            width : 500,
            layout : 'hbox',
            margin : '0 0 0 55',
            reference : 'vacationAccuralForm',
            defaults : {
                labelSeparator : ''
            },
            layout : {
                type : 'column',
                pack : 'start'
            },
            items : [{
                margin : '0 0 0 10',
                width : 75,
                xtype : 'label',
                html : 'Duration',
                flex : 1
            }, {
                margin : '0 0 0 10',
                width : 75,
                xtype : 'label',
                html : 'Accrual Hours',
                flex : 1
            }, {
                margin : '0 0 0 10',
                width : 75,
                xtype : 'label',
                html : 'Max Accural Hours',
                flex : 1
            }]
        },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 10',
                reference : 'Band1Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 1',
                    labelWidth : 40,
                }, {
                    xtype : 'numberfield',
                    hidden : true,
                    name : 'vacationAccuralId'
                },{
                    width : 75,
                    xtype : 'numberfield',
                    hideTrigger : true,
                    name : 'duration',
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    hideTrigger : true,
                    name : 'accuralHours'
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'maxAccuralHours',
                    hideTrigger : true,
                    referene : 'maxAccuralHours'
                } ]
            },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 10',
                reference : 'Band2Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 2',
                    labelWidth : 40,

                },  {
                    xtype : 'numberfield',
                    hidden : true,
                    name : 'vacationAccuralId'
                },{
                    width : 75,
                    xtype : 'numberfield',
                    name : 'duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'accuralHours',
                    hideTrigger : true
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'maxAccuralHours',
                    referene : 'maxAccuralHours',
                    hideTrigger : true
                }]
            },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 10',
                reference : 'Band3Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 3',
                    labelWidth : 40,

                }, {
                    xtype : 'numberfield',
                    hidden : true,
                    name : 'vacationAccuralId'
                }, {
                    width : 75,
                    xtype : 'numberfield',
                    name : 'duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'accuralHours',
                    hideTrigger : true
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'maxAccuralHours',
                    referene : 'maxAccuralHours',
                    hideTrigger : true
                }]
            },{
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 10',
                reference : 'Band4Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 4',
                    labelWidth : 40,

                }, {
                    xtype : 'numberfield',
                    hidden : true,
                    name : 'vacationAccuralId'
                }, {
                    width : 75,
                    xtype : 'numberfield',
                    name : 'duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'accuralHours',
                    hideTrigger : true
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'maxAccuralHours',
                    referene : 'maxAccuralHours',
                    hideTrigger : true
                }]
            }
        ]
    }]
});