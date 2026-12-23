package io.openim.flutter_openim_sdk;

import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertSame;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.clearInvocations;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import android.app.Activity;
import android.app.Application;
import android.content.Context;
import android.net.ConnectivityManager;

import io.flutter.embedding.engine.plugins.FlutterPlugin.FlutterPluginBinding;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.BinaryMessenger;
import org.junit.Before;
import org.junit.Test;

/** Guards the fork's patch that ties the MethodChannel to the Activity, not to the engine. */
public class MethodChannelLifecycleTest {
  private static final String CHANNEL = "flutter_openim_sdk";

  private final BinaryMessenger messenger = mock(BinaryMessenger.class);
  private final FlutterPluginBinding engineBinding = mock(FlutterPluginBinding.class);
  private final ActivityPluginBinding activityBinding = mock(ActivityPluginBinding.class);
  private final FlutterOpenimSdkPlugin plugin = new FlutterOpenimSdkPlugin();
  private BinaryMessenger.BinaryMessageHandler handler;

  @Before
  public void setUp() {
    Context context = mock(Context.class);
    when(context.getSystemService(Context.CONNECTIVITY_SERVICE))
        .thenReturn(mock(ConnectivityManager.class));
    when(engineBinding.getApplicationContext()).thenReturn(context);
    when(engineBinding.getBinaryMessenger()).thenReturn(messenger);

    Activity activity = mock(Activity.class);
    when(activity.getApplication()).thenReturn(mock(Application.class));
    when(activityBinding.getActivity()).thenReturn(activity);

    doAnswer(invocation -> handler = invocation.getArgument(1))
        .when(messenger)
        .setMessageHandler(eq(CHANNEL), any());
  }

  @Test
  public void engineAttachAndDetach_doNotTouchTheChannel() {
    plugin.onAttachedToEngine(engineBinding);
    plugin.onDetachedFromEngine(engineBinding);

    verify(messenger, never()).setMessageHandler(any(), any());
  }

  @Test
  public void activityAttachAndDetach_registerAndUnregister() {
    plugin.onAttachedToEngine(engineBinding);

    plugin.onAttachedToActivity(activityBinding);
    assertNotNull(handler);

    plugin.onDetachedFromActivity();
    assertNull(handler);

    plugin.onAttachedToActivity(activityBinding);
    assertNotNull(handler);
  }

  @Test
  public void configurationChange_reRegistersTheChannel() {
    plugin.onAttachedToEngine(engineBinding);
    plugin.onAttachedToActivity(activityBinding);

    plugin.onDetachedFromActivityForConfigChanges();
    assertNull(handler);

    plugin.onReattachedToActivityForConfigChanges(activityBinding);
    assertNotNull(handler);
  }

  @Test
  public void secondEngineWithoutActivity_keepsTheActiveChannel() {
    plugin.onAttachedToEngine(engineBinding);
    plugin.onAttachedToActivity(activityBinding);
    Object activeChannel = FlutterOpenimSdkPlugin.channel;
    clearInvocations(messenger);

    FlutterOpenimSdkPlugin background = new FlutterOpenimSdkPlugin();
    background.onAttachedToEngine(engineBinding);
    background.onDetachedFromEngine(engineBinding);

    assertSame(activeChannel, FlutterOpenimSdkPlugin.channel);
    verify(messenger, never()).setMessageHandler(eq(CHANNEL), isNull());
  }
}
