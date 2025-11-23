package com.healthapp.health_fit_tracker

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothSocket
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.auth.api.signin.GoogleSignIn
import com.google.android.gms.fitness.Fitness
import com.google.android.gms.fitness.FitnessOptions
import com.google.android.gms.fitness.data.DataType
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.*

class MainActivity: FlutterActivity() {
    private val CHANNEL = "health_fit_tracker/channel"
    private val REQUEST_GOOGLE_FIT_PERMISSIONS = 1001
    private val REQUEST_ENABLE_BT = 1002
    private val REQUEST_BLUETOOTH_PERMISSIONS = 1003
    
    private var bluetoothAdapter: BluetoothAdapter? = null
    private var bluetoothSocket: BluetoothSocket? = null
    private var bluetoothDevice: BluetoothDevice? = null
    private val bluetoothUuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB") // Standard SerialPortService ID
    
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Initialize Bluetooth adapter
        bluetoothAdapter = BluetoothAdapter.getDefaultAdapter()
        
        // Set up method channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            when (call.method) {
                "checkGoogleFitPermissions" -> checkGoogleFitPermissions(result)
                "requestGoogleFitPermissions" -> requestGoogleFitPermissions()
                "enableBluetooth" -> enableBluetooth(result)
                "connectToDevice" -> connectToDevice(call.arguments as String, result)
                "sendData" -> sendData(call.arguments as String, result)
                "disconnectBluetooth" -> disconnectBluetooth(result)
                else -> result.notImplemented()
            }
        }
    }
    
    // Google Fit related methods
    private fun checkGoogleFitPermissions(result: MethodChannel.Result) {
        val fitnessOptions = FitnessOptions.builder()
            .addDataType(DataType.TYPE_STEP_COUNT_DELTA, FitnessOptions.ACCESS_READ)
            .addDataType(DataType.AGGREGATE_STEP_COUNT_DELTA, FitnessOptions.ACCESS_READ)
            .addDataType(DataType.TYPE_HEART_RATE_BPM, FitnessOptions.ACCESS_READ)
            .addDataType(DataType.AGGREGATE_HEART_RATE_SUMMARY, FitnessOptions.ACCESS_READ)
            .build()
            
        val account = GoogleSignIn.getAccountForExtension(this, fitnessOptions)
        val hasPermissions = GoogleSignIn.hasPermissions(account, fitnessOptions)
        
        result.success(hasPermissions)
    }
    
    private fun requestGoogleFitPermissions() {
        val fitnessOptions = FitnessOptions.builder()
            .addDataType(DataType.TYPE_STEP_COUNT_DELTA, FitnessOptions.ACCESS_READ)
            .addDataType(DataType.AGGREGATE_STEP_COUNT_DELTA, FitnessOptions.ACCESS_READ)
            .addDataType(DataType.TYPE_HEART_RATE_BPM, FitnessOptions.ACCESS_READ)
            .addDataType(DataType.AGGREGATE_HEART_RATE_SUMMARY, FitnessOptions.ACCESS_READ)
            .build()
            
        val account = GoogleSignIn.getAccountForExtension(this, fitnessOptions)
        GoogleSignIn.requestPermissions(
            this,
            REQUEST_GOOGLE_FIT_PERMISSIONS,
            account,
            fitnessOptions
        )
    }
    
    // Bluetooth related methods
    private fun enableBluetooth(result: MethodChannel.Result) {
        if (bluetoothAdapter == null) {
            result.error("BLUETOOTH_NOT_SUPPORTED", "Bluetooth is not supported on this device", null)
            return
        }
        
        if (!bluetoothAdapter!!.isEnabled) {
            val enableBtIntent = Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE)
            startActivityForResult(enableBtIntent, REQUEST_ENABLE_BT)
            result.success(false) // Will be handled in onActivityResult
        } else {
            result.success(true)
        }
    }
    
    private fun connectToDevice(deviceAddress: String, result: MethodChannel.Result) {
        if (checkBluetoothPermissions()) {
            try {
                bluetoothDevice = bluetoothAdapter?.getRemoteDevice(deviceAddress)
                bluetoothSocket = bluetoothDevice?.createRfcommSocketToServiceRecord(bluetoothUuid)
                
                Thread {
                    try {
                        bluetoothSocket?.connect()
                        runOnUiThread { result.success(true) }
                    } catch (e: IOException) {
                        runOnUiThread { result.error("CONNECTION_FAILED", e.message, null) }
                        disconnectBluetooth()
                    }
                }.start()
            } catch (e: Exception) {
                result.error("CONNECTION_ERROR", e.message, null)
            }
        } else {
            requestBluetoothPermissions()
            result.error("PERMISSION_DENIED", "Bluetooth permissions not granted", null)
        }
    }
    
    private fun sendData(data: String, result: MethodChannel.Result) {
        if (bluetoothSocket?.isConnected == true) {
            try {
                val outputStream = bluetoothSocket?.outputStream
                outputStream?.write(data.toByteArray())
                result.success(true)
            } catch (e: IOException) {
                result.error("SEND_ERROR", e.message, null)
            }
        } else {
            result.error("NOT_CONNECTED", "Not connected to any device", null)
        }
    }
    
    private fun disconnectBluetooth(result: MethodChannel.Result? = null) {
        try {
            bluetoothSocket?.close()
            bluetoothSocket = null
            result?.success(true)
        } catch (e: IOException) {
            result?.error("DISCONNECT_ERROR", e.message, null)
        }
    }
    
    private fun checkBluetoothPermissions(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.BLUETOOTH_CONNECT
            ) == PackageManager.PERMISSION_GRANTED &&
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.BLUETOOTH_SCAN
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }
    
    private fun requestBluetoothPermissions() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(
                    Manifest.permission.BLUETOOTH_CONNECT,
                    Manifest.permission.BLUETOOTH_SCAN
                ),
                REQUEST_BLUETOOTH_PERMISSIONS
            )
        }
    }
    
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        
        when (requestCode) {
            REQUEST_GOOGLE_FIT_PERMISSIONS -> {
                // Handle Google Fit permission result
                val fitnessOptions = FitnessOptions.builder()
                    .addDataType(DataType.TYPE_STEP_COUNT_DELTA, FitnessOptions.ACCESS_READ)
                    .addDataType(DataType.AGGREGATE_STEP_COUNT_DELTA, FitnessOptions.ACCESS_READ)
                    .addDataType(DataType.TYPE_HEART_RATE_BPM, FitnessOptions.ACCESS_READ)
                    .build()
                    
                val hasPermissions = GoogleSignIn.hasPermissions(
                    GoogleSignIn.getLastSignedInAccount(this),
                    fitnessOptions
                )
                
                // Notify Flutter about the permission result
                flutterEngine?.let {
                    MethodChannel(it.dartExecutor.binaryMessenger, CHANNEL).invokeMethod(
                        "onGoogleFitPermissionsResult",
                        hasPermissions
                    )
                }
            }
            REQUEST_ENABLE_BT -> {
                // Handle Bluetooth enable result
                val isEnabled = resultCode == Activity.RESULT_OK
                flutterEngine?.let {
                    MethodChannel(it.dartExecutor.binaryMessenger, CHANNEL).invokeMethod(
                        "onBluetoothStatusChanged",
                        isEnabled
                    )
                }
            }
        }
    }
    
    override fun onDestroy() {
        super.onDestroy()
        disconnectBluetooth()
    }
}
