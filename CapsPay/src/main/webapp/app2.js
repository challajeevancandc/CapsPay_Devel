Ext.application({
    name: "ExcelApp",

    launch: function () {
        Ext.define("ExcelApp.view.excel.ViewerModel", {
            extend: "Ext.app.ViewModel",
            alias: "viewmodel.excelviewer",
            data: {}
        });

        Ext.define("ExcelApp.view.excel.ViewerController", {
            extend: "Ext.app.ViewController",
            alias: "controller.excelviewer",

            onAfterRender: function (panel) {
                const me = this;
                const fileUrl = panel.fileUrl;
                if (!fileUrl) {
                    Ext.Msg.alert("Error", "No file URL provided.");
                    return;
                }

                fetch(fileUrl)
                    .then(res => res.arrayBuffer())
                    .then(arrayBuffer => {
                        const workbook = XLSX.read(arrayBuffer, { type: "array" });

                        // Gather all sheets into an array
                        const sheetsData = workbook.SheetNames.map(sheetName => {
                            const worksheet = workbook.Sheets[sheetName];
                            const range = XLSX.utils.decode_range(worksheet['!ref']);
                            const sheetData = [];

                            for (let rowNum = range.s.r; rowNum <= range.e.r; rowNum++) {
                                const row = [];
                                for (let colNum = range.s.c; colNum <= range.e.c; colNum++) {
                                    const cellAddress = XLSX.utils.encode_cell({ r: rowNum, c: colNum });
                                    const cell = worksheet[cellAddress];
                                    row.push(cell?.w ?? null);
                                }
                                sheetData.push(row);
                            }

                            return {
                                name: sheetName,
                                data: sheetData
                            };
                        });

                        Ext.defer(() => me.loadAllSheets(sheetsData), 100);
                    })
                    .catch(err => {
                        Ext.Msg.alert("Error", "Failed to load Excel file: " + err.message);
                    });
            },

            loadAllSheets: function (sheetsData) {
                const tabPanel = this.lookupReference("sheetsTabPanel");

                sheetsData.forEach(sheet => {
                    const gridConfig = this.createGridFromSheet(sheet.data);
                    tabPanel.add({
                        xtype: "grid",
                        title: sheet.name,
                        store: gridConfig.store,
                        columns: gridConfig.columns
                    });
                });

                if (tabPanel.items.length > 0) {
                    tabPanel.setActiveTab(0);
                }
            },

            createGridFromSheet: function (sheetData) {
                if (!sheetData || sheetData.length === 0) {
                    return { store: Ext.create("Ext.data.Store"), columns: [] };
                }

                const maxCols = sheetData.reduce((max, row) => Math.max(max, row.length), 0);

                function getExcelColumnName(index) {
                    let name = "";
                    while (index >= 0) {
                        name = String.fromCharCode((index % 26) + 65) + name;
                        index = Math.floor(index / 26) - 1;
                    }
                    return name;
                }

                // Columns (A, B, C…)
                const columns = [];
                for (let i = 0; i < maxCols; i++) {
                    columns.push({
                        text: getExcelColumnName(i),
                        dataIndex: "col" + i,
                        width: 160
                    });
                }

                // Data mapping
                const data = sheetData.map(row => {
                    const record = {};
                    for (let i = 0; i < maxCols; i++) {
                        record["col" + i] = row[i] !== undefined ? row[i] : null;
                    }
                    return record;
                });

                const store = Ext.create("Ext.data.Store", {
                    fields: columns.map(col => col.dataIndex),
                    data: data
                });

                return { store, columns };
            }
        });

        Ext.define("ExcelApp.view.excel.Viewer", {
            extend: "Ext.panel.Panel",
            xtype: "excelviewer",

            controller: "excelviewer",
            viewModel: "excelviewer",
            layout: "fit",
            config: {
                fileUrl: null
            },
            listeners: {
                afterrender: "onAfterRender"
            },
            items: [
                {
                    xtype: "tabpanel",
                    reference: "sheetsTabPanel",
                    items: [] // filled dynamically
                }
            ]
        });

        // App Entry
        Ext.create("Ext.container.Viewport", {
            layout: "fit",
            items: [
                {
                    xtype: "excelviewer",
                 //   fileUrl: "Robert.xlsm"
                  //  fileUrl: "LUMINEERS.xlsx" // Replace with your Excel file
                    fileUrl: "BOOTLEGGERS.xlsx"
                }
            ]
        });
    }
});