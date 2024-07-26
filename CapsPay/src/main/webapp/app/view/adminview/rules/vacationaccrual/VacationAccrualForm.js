Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualForm',{
    extend : 'Ext.form.Panel',
    xtype: 'rules-vacationaccrualForm',
    requires:['CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', 'Ext.grid.plugin.RowExpander','CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel'],
    viewModel: {
        type: 'rules-vacationaccrual-viewmodel'
    },
    fieldDefaults : {
        labelSeparator : '',
        anchor : '100%'
    },
    items : [{
        xtype: 'box',
        margin: '0 0 10 0',
        hidden: false,
        autoEl: {
            tag: 'hr',
        }
    },{
        xtype : 'grid',
        scrollable : true,
        border: true,
        columnLines:true,
        resizable: true,
        width: '70%',
        overflowY: 'scroll',
        minHeight: 200,
        reference : 'vacationAccrualGrid',
        plugins: [{
            ptype: 'rowexpander',
            rowBodyTpl : '<div class="vacation-history-rowexpander"></div>',
            expandOnDblClick: false,
            toggleRow : function (rowIdx, record) {
                // make a db call here to get the data
                var rowNode = this.view.getNode(rowIdx),
                    row = Ext.get(rowNode),
                    nextBd = Ext.get(row).down(this.rowBodyTrSelector),
                    hiddenCls = this.rowBodyHiddenCls,
                    record = this.view.getRecord(rowNode);
                grid = this.getCmp();
                var templateBody = Ext.get(row).down('.vacation-history-rowexpander');
                templateBody.id = 'vacation_HistoryGrid_Row-' + record.get('batchId');
                if (row.hasCls(this.rowCollapsedCls)) {
                    row.removeCls(this.rowCollapsedCls);
                    nextBd.removeCls(hiddenCls);
                    if (grid.getStore().getAt(rowIdx).dirty && rowNode.isDirty != undefined && !rowNode.isDirty) {
                        rowNode.isDirty = true;
                        delete rowNode.grid;
                    } else if (!grid.getStore().getAt(rowIdx).dirty && rowNode.isDirty != undefined && rowNode.isDirty) {
                        delete rowNode.isDirty;
                        delete rowNode.grid;
                    }
                    var paramsObject = {
                        eorEmployeeId: record.get('eorEmployeeId'),
                        clientId: Helper.getClientId()
                    }
                    var nestedStore = Helper.getStoreObject('vacationAccrualController/getVacationEmployeeDetails','CapsPay.model.rules.VacationAccrualHistory',paramsObject,false)  // this.view.getStore('vacationAccrualHistoryStore');
                    nestedStore.load(function (records, operation, success) {
                        if(success ){
                            if(records.length > 0) {
                                if (rowNode.grid == undefined) {
                                    var grid1 = Ext.create('Ext.grid.Panel', {
                                        renderTo: templateBody,
                                        requires: ['CapsPay.model.rules.VacationAccrualHistory'],
                                        enableColumnHide: false,
                                        columnLines: true,
                                        border: true,
                                        width: '70%',
                                        autoHeight: true,
                                        frame: true,
                                        overflowY: 'auto',
                                        model: 'CapsPay.model.rules.VacationAccrualHistory',
                                        columns: [{
                                            text: 'Check Number',
                                            dataIndex: 'checkNumber',
                                            flex: 1
                                        }, {
                                            text: 'Vacation Accrued',
                                            dataIndex: 'vacationAccrued',
                                            flex: 1
                                        }, {
                                            text: 'Vacation Taken',
                                            dataIndex: 'VacationTaken',
                                            flex: 1
                                        }, {
                                            text: 'Vacation Available',
                                            dataIndex: 'VacationAvailable',
                                            flex: 1
                                        }],store : {
                                            model : 'CapsPay.model.rules.VacationAccrualHistory'
                                        }
                                    });
                                    rowNode.grid = grid1;
                                    for(var i=0;i<records.length;i++){
                                        var history = Ext.create('CapsPay.model.rules.VacationAccrualHistory');
                                        history.set('checkNumber',records[i].get('checkNumber') != "" ? records[i].get('checkNumber') : 'N/A');
                                        history.set('vacationAccrued',records[i].get('vacationAccrued'));
                                        history.set('VacationTaken',records[i].get('VacationTaken'));
                                        history.set('VacationAvailable',records[i].get('VacationAvailable'));
                                        grid1.getStore().add(history);
                                    }
                                    if (grid.getStore().getAt(rowIdx).dirty) {
                                        rowNode.isDirty = true;
                                    } else {
                                        rowNode.isDirty = false;
                                    }

                                    grid1.getEl().swallowEvent(['mousedown', 'mouseup', 'contextmenu', 'mouseover', 'mouseout',
                                        'mousemove', 'click', 'dblclick', 'focus', 'focusenter', 'focuschange']);
                                }
                            } else{
                                if (rowNode.grid == undefined) {
                                    var grid1 = Ext.create('Ext.Component', {
                                        renderTo: templateBody,
                                        html: '<p><h3>&nbsp;&nbsp;&nbsp;No Vacation Accrual History Data Found.</h3></p>'
                                    });
                                    rowNode.grid = grid1;
                                    if (grid.getStore().getAt(rowIdx).dirty) {
                                        rowNode.isDirty = true;
                                    } else {
                                        rowNode.isDirty = false;
                                    }
                                }
                            }

                        }
                    });
                    // if condition to check if the employee has any data(Num. Of Records from the db call made above)
                }else{
                    row.addCls(this.rowCollapsedCls);
                    nextBd.addCls(this.rowBodyHiddenCls);
                }

            }
        }],
        columns : [{
            text : 'SSN',
            dataIndex : 'last4SSN',
            flex : 1
        },{
            text : 'First Name',
            dataIndex : 'firstName',
            flex : 1
        },{
            text : 'Last Name',
            dataIndex : 'lastName',
            flex : 1
        },{
            text : 'Employee Type',
            maxWidth: 120,
            dataIndex : 'employeeType',
            flex : 1
        },{
            text : 'Hire Date',
            maxWidth: 120,
            dataIndex : 'hireDate',
            flex : 1
        },{
            text: 'Worked Hours',
            dataIndex: 'workedHours',
            flex: 1
        },{
            text: 'Vacation Accrued',
            dataIndex: 'vacationAccrued',
            flex: 1
        },{
            text: 'Vacation Taken',
            dataIndex: 'vacationTaken',
            flex: 1
        },{
            text: 'Vacation Available',
            dataIndex: 'vacationAvailable',
            flex: 1
        },{
            text: 'Eligible',
            maxWidth: 100,
            dataIndex: 'eligible',
            flex: 1
        },{
            text: 'Excluded from calculation',
            dataIndex: 'isExcludeFromCalculation',
            flex: 1
        }],bind : {
            store : '{vacationAccrualFormStore}'
        }
    }]
});
