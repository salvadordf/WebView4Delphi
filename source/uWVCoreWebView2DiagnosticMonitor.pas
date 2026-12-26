unit uWVCoreWebView2DiagnosticMonitor;

{$IFDEF FPC}{$MODE Delphi}{$ENDIF}

{$I webview2.inc}

interface

uses
  {$IFDEF DELPHI16_UP}
  System.Classes, System.Types, System.UITypes, System.SysUtils, Winapi.ActiveX,
  {$ELSE}
  Classes, Graphics, SysUtils, ActiveX,
  {$ENDIF}
  uWVTypeLibrary, uWVTypes;

type
  /// <summary>
  /// <para>A diagnostic monitor that receives diagnostic signals
  /// from all layers - WebView, Profile, and Environment.</para>
  ///
  /// <para>Created via
  /// `ICoreWebView2Environment16.CreateDiagnosticMonitor`.
  /// Each monitor has its own filters and event handlers,
  /// allowing multiple independent consumers (for example,
  /// one for telemetry, one for a debug panel).</para>
  ///
  /// <para>The monitor is active from creation until it is
  /// released. Releasing the monitor automatically stops all
  /// events and clears all filters.</para>
  ///
  /// <para>All members of this interface must be called on the
  /// same thread that created the
  /// `ICoreWebView2Environment`. Calling from a different
  /// thread returns `RPC_E_WRONG_THREAD`. Handlers must
  /// not block this thread.</para>
  /// </summary>
  /// <remarks>
  /// <para><see href="https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/icorewebview2diagnosticmonitor?view=webview2-1.0.4438-prerelease">See the ICoreWebView2DiagnosticMonitor article.</see></para>
  /// </remarks>
  TCoreWebView2DiagnosticMonitor = class
    protected
      FBaseIntf                  : ICoreWebView2DiagnosticMonitor;
      FDiagnosticReceivedToken   : EventRegistrationToken;
      FMonitorID                 : cardinal;

      function  GetInitialized : boolean;

      procedure InitializeFields;
      procedure InitializeTokens;
      procedure RemoveAllEvents;

      function  AddDiagnosticReceivedEvent(const aBrowserComponent : TComponent) : boolean;

    public
      constructor Create(const aBaseIntf : ICoreWebView2DiagnosticMonitor); reintroduce;
      destructor  Destroy; override;
      /// <summary>
      /// Adds all the events of this class to an existing TWVBrowserBase instance.
      /// </summary>
      /// <param name="aBrowserComponent">The TWVBrowserBase instance.</param>
      function    AddAllBrowserEvents(const aBrowserComponent : TComponent) : boolean;
      /// <summary>
      /// <para>Sets a diagnostic filter for the specified category.
      /// After this call, `DiagnosticReceived` will fire for
      /// events in this category that match the JSON criteria.</para>
      ///
      /// <para>The filter JSON schema is category-specific and is
      /// documented on the corresponding
      /// `COREWEBVIEW2_DIAGNOSTIC_CATEGORY` enum value.</para>
      ///
      /// <para>Pass `"{}"` as `jsonFilter` to receive all events
      /// in the category without field-level filtering.</para>
      ///
      /// <para>Calling this method again for the same category
      /// replaces the previous filter for that category.</para>
      ///
      /// <para>Returns `E_INVALIDARG` if `jsonFilter` is an empty
      /// string, is malformed JSON, or does not match the
      /// category's filter schema. On failure, the filter
      /// state is unchanged.</para>
      /// </summary>
      function    SetDiagnosticFilter(Category: TWVDiagnosticCategory = COREWEBVIEW2_DIAGNOSTIC_CATEGORY_NETWORK_REQUEST; const jsonFilter: wvstring = '{}'): boolean;
      /// <summary>
      /// <para>Removes the diagnostic filter for the specified
      /// category. After this call, `DiagnosticReceived`
      /// will no longer fire for events in this category.</para>
      ///
      /// <para>If no filter was previously set for the category,
      /// this method is a no-op and returns True.</para>
      /// </summary>
      function    RemoveDiagnosticFilter(Category: TWVDiagnosticCategory = COREWEBVIEW2_DIAGNOSTIC_CATEGORY_NETWORK_REQUEST): boolean;
      /// <summary>
      /// <para>Release the diagnostic subscription and any registered
      /// handlers. The application should call this API when no
      /// access to the monitor is needed any more, to ensure
      /// that the underlying resources are released timely even
      /// if the monitor object itself is not released due to
      /// some leaked reference.</para>
      /// </summary>
      function    Close: boolean;

      /// <summary>
      /// Returns true when the interface implemented by this class is fully initialized.
      /// </summary>
      property Initialized                     : boolean                        read GetInitialized;
      /// <summary>
      /// Returns the interface implemented by this class.
      /// </summary>
      property BaseIntf                        : ICoreWebView2DiagnosticMonitor read FBaseIntf;
      /// <summary>
      /// Custom unique identifier of the current diagnostic monitor.
      /// </summary>
      property MonitorID                       : cardinal                       read FMonitorID;
  end;

implementation

uses
  uWVMiscFunctions, uWVBrowserBase, uWVCoreWebView2Delegates, uWVLoader;

constructor TCoreWebView2DiagnosticMonitor.Create(const aBaseIntf: ICoreWebView2DiagnosticMonitor);
begin
  inherited Create;

  InitializeFields;

  FBaseIntf := aBaseIntf;

  if assigned(GlobalWebView2Loader) then
    FMonitorID := GlobalWebView2Loader.NextMonitorID;
end;

destructor TCoreWebView2DiagnosticMonitor.Destroy;
begin
  try
    RemoveAllEvents;
    InitializeFields;
  finally
    inherited Destroy;
  end;
end;

procedure TCoreWebView2DiagnosticMonitor.InitializeFields;
begin
  FBaseIntf  := nil;
  FMonitorID := 0;

  InitializeTokens;
end;

procedure TCoreWebView2DiagnosticMonitor.InitializeTokens;
begin
  FDiagnosticReceivedToken.value := 0;
end;

procedure TCoreWebView2DiagnosticMonitor.RemoveAllEvents;
begin
  if Initialized then
    try
      try
        if (FDiagnosticReceivedToken.value <> 0) then
          FBaseIntf.remove_DiagnosticReceived(FDiagnosticReceivedToken);
      except
        on e : exception do
          if CustomExceptionHandler('TCoreWebView2DiagnosticMonitor.RemoveAllEvents', e) then raise;
      end;
    finally
      InitializeTokens;
    end;
end;

function TCoreWebView2DiagnosticMonitor.AddDiagnosticReceivedEvent(const aBrowserComponent : TComponent) : boolean;
var
  TempHandler : ICoreWebView2DiagnosticReceivedEventHandler;
begin
  Result := False;

  if Initialized and (FDiagnosticReceivedToken.value = 0) then
    try
      TempHandler := TCoreWebView2DiagnosticReceivedEventHandler.Create(TWVBrowserBase(aBrowserComponent), MonitorID);
      Result      := succeeded(FBaseIntf.add_DiagnosticReceived(TempHandler, FDiagnosticReceivedToken));
    finally
      TempHandler := nil;
    end;
end;

function TCoreWebView2DiagnosticMonitor.AddAllBrowserEvents(const aBrowserComponent : TComponent) : boolean;
begin
  Result := AddDiagnosticReceivedEvent(aBrowserComponent);
end;

function TCoreWebView2DiagnosticMonitor.GetInitialized : boolean;
begin
  Result := assigned(FBaseIntf);
end;

function TCoreWebView2DiagnosticMonitor.RemoveDiagnosticFilter(Category: TWVDiagnosticCategory): boolean;
begin
  Result := Initialized and
            succeeded(FBaseIntf.RemoveDiagnosticFilter(Category));
end;

function TCoreWebView2DiagnosticMonitor.SetDiagnosticFilter(      Category   : TWVDiagnosticCategory;
                                                            const jsonFilter : wvstring): boolean;
begin
  Result := Initialized and
            succeeded(FBaseIntf.SetDiagnosticFilter(Category, PWideChar(jsonFilter)));
end;

function TCoreWebView2DiagnosticMonitor.Close: boolean;
begin
  Result := Initialized and
            succeeded(FBaseIntf.Close);
end;

end.
