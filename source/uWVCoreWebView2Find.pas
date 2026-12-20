unit uWVCoreWebView2Find;

{$IFDEF FPC}{$MODE Delphi}{$ENDIF}

{$I webview2.inc}

interface

uses
  {$IFDEF DELPHI16_UP}
  System.Classes, System.Types, System.UITypes, System.SysUtils, Winapi.ActiveX,
  {$ELSE}
  Classes, Graphics, SysUtils, ActiveX,
  {$ENDIF}
  uWVTypeLibrary;

type
  /// <summary>
  /// Class providing methods and properties for finding and navigating through text in the web view.
  /// This class allows for finding text, navigation between matches, and customization of the find UI.
  /// </summary>
  /// <remarks>
  /// <para><see href="https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/icorewebview2find">See the ICoreWebView2Find article.</see></para>
  /// </remarks>
  TCoreWebView2Find = class
    protected
      FBaseIntf                       : ICoreWebView2Find;
      FActiveMatchIndexChangedToken   : EventRegistrationToken;
      FMatchCountChangedToken         : EventRegistrationToken;

      function  GetInitialized : boolean;
      function  GetActiveMatchIndex : integer;
      function  GetMatchCount : integer;

      procedure InitializeFields;
      procedure InitializeTokens;
      procedure RemoveAllEvents;

      function  AddActiveMatchIndexChangedEvent(const aBrowserComponent : TComponent) : boolean;
      function  AddMatchCountChangedEvent(const aBrowserComponent : TComponent) : boolean;

    public
      constructor Create(const aBaseIntf : ICoreWebView2Find); reintroduce;
      destructor  Destroy; override;
      /// <summary>
      /// Adds all the events of this class to an existing TWVBrowserBase instance.
      /// </summary>
      /// <param name="aBrowserComponent">The TWVBrowserBase instance.</param>
      function    AddAllBrowserEvents(const aBrowserComponent : TComponent) : boolean;
      /// <summary>
      /// <para>Initiates a find using the specified find options asynchronously.</para>
      ///
      /// <para>Initiates a find operation using the specified options asynchronously.
      /// Starting find is an asynchronous operation and can be configured with
      /// notification handlers to know when the starting find operation has
      /// completed. The Find dialog will appear after the StartAsync operation
      /// completes. Note that the async behavior only applies to starting the
      /// find, not to the entire find dialog session.</para>
      ///
      /// <para>Displays the Find bar and starts the find session, replacing any
      /// existing session. Shows the Find bar even with empty search strings
      /// (no actual finding occurs). Supports HTML and TXT document queries;
      /// silently fails on unsupported formats. FindOptions changes after
      /// initiation don't affect the active session.</para>
      ///
      /// <para>The async action completes when the Find bar UI displays the search term
      /// and the match counter populates (may have slight latency). The
      /// 'MatchCountChanged' and 'ActiveMatchIndexChanged' events fire only after
      /// completion with default values of -1 for active match index and 0 for
      /// match count before completion.</para>
      ///
      /// <para>To start a new session from the first match, call '%Stop()' before
      /// '%Start()'. Consecutive calls with the same options continue from the
      /// current position. Without parameters, it behaves as 'FindNext' or
      /// 'FindPrevious' based on the last action (defaults to forward). Different
      /// search terms always start a new session from the document beginning.</para>
      /// </summary>
      /// <remarks>
      /// <para><see href="https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/icorewebview2find#start">See the ICoreWebView2Find article.</see></para>
      /// </remarks>
      function    Start(const options: ICoreWebView2FindOptions;
                        const handler: ICoreWebView2FindStartCompletedHandler) : boolean;
      /// <summary>
      /// <para>Navigates to the next match in the document.</para>
      /// <para>If there are no more matches to find, FindNext will wrap around to the
      /// first match's index.</para>
      ///
      /// <para>If called when there is no find session active, 'FindNext' returns
      /// 'HRESULT_FROM_WIN32(ERROR_INVALID_STATE)'.</para>
      /// </summary>
      /// <remarks>
      /// <para><see href="https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/icorewebview2find#findnext">See the ICoreWebView2Find article.</see></para>
      /// </remarks>
      function    FindNext : boolean;
      /// <summary>
      /// <para>Navigates to the previous match in the document.</para>
      /// <para>If there are no more matches to find, FindPrevious will wrap around to
      /// the last match's index.</para>
      ///
      /// <para>If called when there is no find session active, 'FindPrevious' returns
      /// 'HRESULT_FROM_WIN32(ERROR_INVALID_STATE)'.</para>
      /// </summary>
      /// <remarks>
      /// <para><see href="https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/icorewebview2find#findprevious">See the ICoreWebView2Find article.</see></para>
      /// </remarks>
      function    FindPrevious : boolean;
      /// <summary>
      /// <para>Stops the current 'Find' session and hides the 'Find' bar. Stopping
      /// 'Find' is an asynchronous operation and can be configured with
      /// notification handlers to know when stopping find operation has
      /// completed. The 'Find' dialog will disappear before the Stop operation
      /// completes.</para>
      /// <para>If called with no Find session active, it will silently do nothing.</para>
      /// </summary>
      /// <remarks>
      /// <para><see href="https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/icorewebview2find#stopt">See the ICoreWebView2Find article.</see></para>
      /// </remarks>
      function    Stop : boolean;

      /// <summary>
      /// Returns true when the interface implemented by this class is fully initialized.
      /// </summary>
      property Initialized                     : boolean                  read GetInitialized;
      /// <summary>
      /// Returns the interface implemented by this class.
      /// </summary>
      property BaseIntf                        : ICoreWebView2Find        read FBaseIntf;
      /// <summary>
      /// Retrieves the index of the currently active match in the find session. Returns the index of the currently active match, or -1 if there is no active match.
      /// The index starts at 1 for the first match.
      /// </summary>
      /// <remarks>
      /// <para><see href="https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/icorewebview2find#get_activematchindex">See the ICoreWebView2Find article.</see></para>
      /// </remarks>
      property ActiveMatchIndex                : integer                  read GetActiveMatchIndex;
      /// <summary>
      /// Gets the total count of matches found in the current document based on the last find session's criteria. Returns the total count of matches.
      /// </summary>
      /// <remarks>
      /// <para><see href="https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/icorewebview2find#get_matchcount">See the ICoreWebView2Find article.</see></para>
      /// </remarks>
      property MatchCount                      : integer                  read GetMatchCount;
  end;

implementation

uses
  uWVMiscFunctions, uWVBrowserBase, uWVCoreWebView2Delegates;

constructor TCoreWebView2Find.Create(const aBaseIntf: ICoreWebView2Find);
begin
  inherited Create;

  InitializeFields;

  FBaseIntf := aBaseIntf;
end;

destructor TCoreWebView2Find.Destroy;
begin
  try
    RemoveAllEvents;
    InitializeFields;
  finally
    inherited Destroy;
  end;
end;

procedure TCoreWebView2Find.InitializeFields;
begin
  FBaseIntf := nil;

  InitializeTokens;
end;

procedure TCoreWebView2Find.InitializeTokens;
begin
  FActiveMatchIndexChangedToken.value := 0;
  FMatchCountChangedToken.value       := 0;
end;

procedure TCoreWebView2Find.RemoveAllEvents;
begin
  if Initialized then
    try
      try
        if (FActiveMatchIndexChangedToken.value <> 0) then
          FBaseIntf.remove_ActiveMatchIndexChanged(FActiveMatchIndexChangedToken);

        if (FMatchCountChangedToken.value <> 0) then
          FBaseIntf.remove_MatchCountChanged(FMatchCountChangedToken);
      except
        on e : exception do
          if CustomExceptionHandler('TCoreWebView2Find.RemoveAllEvents', e) then raise;
      end;
    finally
      InitializeTokens;
    end;
end;

function TCoreWebView2Find.AddActiveMatchIndexChangedEvent(const aBrowserComponent : TComponent) : boolean;
var
  TempHandler : ICoreWebView2FindActiveMatchIndexChangedEventHandler;
begin
  Result := False;

  if Initialized and (FActiveMatchIndexChangedToken.value = 0) then
    try
      TempHandler := TCoreWebView2FindActiveMatchIndexChangedEventHandler.Create(TWVBrowserBase(aBrowserComponent));
      Result      := succeeded(FBaseIntf.add_ActiveMatchIndexChanged(TempHandler, FActiveMatchIndexChangedToken));
    finally
      TempHandler := nil;
    end;
end;

function TCoreWebView2Find.AddMatchCountChangedEvent(const aBrowserComponent : TComponent) : boolean;
var
  TempHandler : ICoreWebView2FindMatchCountChangedEventHandler;
begin
  Result := False;

  if Initialized and (FMatchCountChangedToken.value = 0) then
    try
      TempHandler := TCoreWebView2FindMatchCountChangedEventHandler.Create(TWVBrowserBase(aBrowserComponent));
      Result      := succeeded(FBaseIntf.add_MatchCountChanged(TempHandler, FMatchCountChangedToken));
    finally
      TempHandler := nil;
    end;
end;

function TCoreWebView2Find.AddAllBrowserEvents(const aBrowserComponent : TComponent) : boolean;
begin
  Result := AddActiveMatchIndexChangedEvent(aBrowserComponent) and
            AddMatchCountChangedEvent(aBrowserComponent);
end;

function TCoreWebView2Find.GetInitialized : boolean;
begin
  Result := assigned(FBaseIntf);
end;

function TCoreWebView2Find.GetActiveMatchIndex : integer;
var
  TempResult : SYSINT;
begin
  if Initialized and
     succeeded(FBaseIntf.Get_ActiveMatchIndex(TempResult)) then
    Result := TempResult
   else
    Result := -1;
end;

function TCoreWebView2Find.GetMatchCount : integer;
var
  TempResult : SYSINT;
begin
  if Initialized and
     succeeded(FBaseIntf.Get_MatchCount(TempResult)) then
    Result := TempResult
   else
    Result := 0;
end;

function TCoreWebView2Find.Start(const options: ICoreWebView2FindOptions;
                                 const handler: ICoreWebView2FindStartCompletedHandler) : boolean;
begin
  Result := Initialized and
            succeeded(FBaseIntf.Start(options, handler));
end;

function TCoreWebView2Find.FindNext : boolean;
begin
  Result := Initialized and
            succeeded(FBaseIntf.FindNext);
end;

function TCoreWebView2Find.FindPrevious : boolean;
begin
  Result := Initialized and
            succeeded(FBaseIntf.FindPrevious);
end;

function TCoreWebView2Find.Stop : boolean;
begin
  Result := Initialized and
            succeeded(FBaseIntf.Stop);
end;

end.
