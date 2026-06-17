module Main exposing (main)

import Browser
import Browser.Navigation as Nav
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (on)
import Json.Decode as Decode
import Process
import Task
import Url



-- MODEL


type Route
    = Forside
    | Gard
    | Om
    | NotFound


type alias Model =
    { key : Nav.Key
    , url : Url.Url
    , route : Route
    , imagesLoaded : Int
    , totalImages : Int
    , preloadComplete : Bool
    , showPreloader : Bool
    }


allImages : List String
allImages =
    [ "/bilder/IMG_8736.jpeg"
    , "/bilder/IMG_0448.jpeg"
    , "/bilder/IMG_6940.jpeg"
    , "/bilder/IMG_7387.jpeg"
    , "/bilder/IMG_9283.jpeg"
    , "/bilder/IMG_0001.jpeg"
    , "/bilder/IMG_8729.jpeg"
    , "/bilder/IMG_8736.jpeg"
    , "/bilder/IMG_3720.jpeg"
    , "/bilder/IMG_7142.jpeg"
    , "/bilder/IMG_9462.jpeg"
    , "/bilder/IMG_0231.jpeg"
    ]


parseUrl : Url.Url -> Route
parseUrl url =
    case url.path of
        "/" ->
            Forside

        "/gard" ->
            Gard

        "/om" ->
            Om

        _ ->
            NotFound


init : () -> Url.Url -> Nav.Key -> ( Model, Cmd Msg )
init flags url key =
    let
        model =
            Model key url (parseUrl url) 0 (List.length allImages) False False
    in
    ( model, startPreloaderTimer )



-- UPDATE


type Msg
    = LinkClicked Browser.UrlRequest
    | UrlChanged Url.Url
    | ImageLoaded
    | ShowPreloader


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        LinkClicked urlRequest ->
            case urlRequest of
                Browser.Internal url ->
                    ( model, Nav.pushUrl model.key (Url.toString url) )

                Browser.External href ->
                    ( model, Nav.load href )

        UrlChanged url ->
            ( { model | url = url, route = parseUrl url }
            , Cmd.none
            )

        ImageLoaded ->
            let
                newLoadedCount =
                    model.imagesLoaded + 1

                isComplete =
                    newLoadedCount >= model.totalImages
            in
            ( { model
                | imagesLoaded = newLoadedCount
                , preloadComplete = isComplete
              }
            , Cmd.none
            )

        ShowPreloader ->
            if model.preloadComplete then
                ( model, Cmd.none )

            else
                ( { model | showPreloader = True }, Cmd.none )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.none



-- VIEW


view : Model -> Browser.Document Msg
view model =
    let
        ( title, content ) =
            case model.route of
                Forside ->
                    ( "eidjord.no", viewForsidenContent )

                Gard ->
                    ( "Eidjord gård | eidjord.no", viewGardContent )

                Om ->
                    ( "Om | eidjord.no", viewOmContent )

                NotFound ->
                    ( "Side ikke funnet | eidjord.no", viewNotFoundContent )
    in
    Browser.Document title
        [ if model.preloadComplete then
            div [] [ viewNavbar, content, viewFooter ]

          else if model.showPreloader then
            viewPreloader model

          else
            text ""
        ]


startPreloaderTimer : Cmd Msg
startPreloaderTimer =
    Process.sleep 1200
        |> Task.perform (\_ -> ShowPreloader)


viewPreloader : Model -> Html Msg
viewPreloader model =
    let
        progressPercentage =
            toFloat model.imagesLoaded
                / toFloat model.totalImages
                * 100
                |> round
    in
    div [ style "position" "fixed", style "top" "0", style "left" "0", style "width" "100%", style "height" "100vh", style "background" "#f8f9fa", style "display" "flex", style "flex-direction" "column", style "align-items" "center", style "justify-content" "center", style "z-index" "9999" ]
        [ h2 [ style "margin-bottom" "2rem", style "color" "#495057" ] [ text "Laster Eidjord..." ]
        , div [ style "width" "300px", style "max-width" "90%" ]
            [ div [ style "background" "#e9ecef", style "height" "8px", style "border-radius" "4px", style "overflow" "hidden" ]
                [ div [ style "background" "#007bff", style "height" "100%", style "width" (String.fromInt progressPercentage ++ "%"), style "transition" "width 0.3s ease" ] [] ]
            ]
        , p [ style "margin-top" "1rem", style "color" "#6c757d", style "font-size" "0.9rem" ]
            [ text (String.fromInt model.imagesLoaded ++ " av " ++ String.fromInt model.totalImages ++ " bilder lastet") ]
        , viewPreloadImages allImages
        ]


viewPreloadImages : List String -> Html Msg
viewPreloadImages images =
    div [ style "display" "none" ] (List.map viewPreloadImage images)


viewPreloadImage : String -> Html Msg
viewPreloadImage imageUrl =
    img
        [ src imageUrl
        , alt ""
        , attribute "aria-hidden" "true"
        , on "load" (Decode.succeed ImageLoaded)
        ]
        []


viewNavbar : Html Msg
viewNavbar =
    nav []
        [ div [ class "brand" ] [ a [ href "/" ] [ text "EIDJORD" ] ]
        , ul []
            [ li [] [ a [ href "/" ] [ text "Hjem" ] ]
            , li [] [ a [ href "/gard" ] [ text "Gård" ] ]
            , li [] [ a [ href "/om" ] [ text "Om oss" ] ]
            ]
        ]


viewFooter : Html Msg
viewFooter =
    footer []
        [ h3 [] [ text "Eidjord" ]
        , p [] [ text "Lillesand, Agder" ]
        , p [ style "font-size" "0.9rem", style "opacity" "0.7" ] [ text "post@eidjord.no" ]
        ]


viewForsidenContent : Html Msg
viewForsidenContent =
    div []
        [ -- Hero Section
          div [ class "hero" ]
            [ div [ class "hero-content" ]
                [ h1 [] [ text "Eidjord i Høvåg" ]
                , p [] [ text "Natur, jordbruk og kystkultur" ]
                , a [ href "/gard", class "btn" ] [ text "Utforsk gården" ]
                ]
            ]

        -- Intro Text
        , section [ class "section-text" ]
            [ h2 [] [ text "Et rolig sted ved sjøen" ]
            , p [] [ text "Eidjord er et lite sted i Høvåg, omgitt av skog, åker og skjærgård. Her lever vi tett på naturen med fokus på bærekraft og dyrevelferd." ]
            ]

        -- Cards Grid
        , section [ class "section-products" ]
            [ h2 [ class "text-center" ] [ text "Opplev Eidjord" ]
            , div [ class "grid" ]
                [ viewCard "/gard"
                    "/bilder/sauer/IMG_8736.jpeg"
                    "Gården"
                    "Småskala drift med høner, kalkuner og sauer. Fokus på dyrevelferd og kvalitet."
                , viewCard "/om"
                    "/bilder/IMG_0448.jpeg"
                    "Naturen"
                    "Skjærgård, skog og jordbruksland. Et landskap preget av historie og tradisjoner."
                , viewCard "/om"
                    "/bilder/IMG_6940.jpeg"
                    "Om Oss"
                    "Kontaktinformasjon og historien bak Eidjord."
                ]
            ]
        ]


viewCard : String -> String -> String -> String -> Html Msg
viewCard linkUrl imageUrl title description =
    a [ href linkUrl, style "text-decoration" "none" ]
        [ article [ class "product-card" ]
            [ div [ class "card-image", style "background-image" ("url('" ++ imageUrl ++ "')") ] []
            , div [ class "card-content" ]
                [ h3 [] [ text title ]
                , p [] [ text description ]
                , div [ class "card-action" ] [ text "Les mer →" ]
                ]
            ]
        ]


viewGardContent : Html Msg
viewGardContent =
    div []
        [ div [ class "hero", style "height" "60vh", style "background-image" "url('/bilder/IMG_7387.jpeg')", style "background-position" "top center" ]
            [ div [ class "hero-content" ]
                [ h1 [] [ text "Livet på gården" ]
                , p [] [ text "Dyr, drift og dagligliv" ]
                ]
            ]
        , section [ class "section-text" ]
            [ p [] [ text "Eidjord gård har en lang historie med jordbruk og dyrehold. I dag drives gården med fokus på dyrevelferd og bærekraftige metoder. Dyrene på gården får gå fritt ute store deler av året, og beiter i naturlige omgivelser." ]
            ]
        , div [ class "animal-sections" ]
            [ viewAnimalSection
                { title = "Sauer"
                , description = "Gammel norsk spelsau holder kulturlandskapet i hevd og gir både ull og kjøtt."
                , images =
                    [ "/bilder/IMG_0001.jpeg"
                    , "/bilder/IMG_8729.jpeg"
                    , "/bilder/IMG_8736.jpeg"
                    ]
                }
            , viewAnimalSection
                { title = "Høner"
                , description = "Frittgående høner som lever tett på naturen og leverer egg med rik smak."
                , images =
                    [ "/bilder/IMG_3720.jpeg"
                    , "/bilder/IMG_7142.jpeg"
                    , "/bilder/IMG_9462.jpeg"
                    ]
                }
            , viewAnimalSection
                { title = "Kalkuner"
                , description = "Nysgjerrige og sosiale kalkuner som vokser opp i trygge omgivelser."
                , images =
                    [ "/bilder/IMG_0231.jpeg"
                    , "/bilder/IMG_0231.jpeg"
                    , "/bilder/IMG_0231.jpeg"
                    ]
                }
            ]
        ]


type alias AnimalSection =
    { title : String
    , description : String
    , images : List String
    }


viewAnimalSection : AnimalSection -> Html Msg
viewAnimalSection animal =
    section [ class "animal-section" ]
        [ div [ class "animal-info" ]
            [ h2 [] [ text animal.title ]
            , p [] [ text animal.description ]
            ]
        , div [ class "animal-gallery" ] (List.map viewAnimalImage animal.images)
        ]


viewAnimalImage : String -> Html Msg
viewAnimalImage imageUrl =
    div [ class "animal-photo", style "background-image" ("url('" ++ imageUrl ++ "')") ] []


viewOmContent : Html Msg
viewOmContent =
    div []
        [ div [ class "hero", style "height" "50vh", style "background-image" "url('/bilder/IMG_9283.jpeg')" ]
            [ div [ class "hero-content" ]
                [ h1 [] [ text "Om oss" ] ]
            ]
        , section [ class "section-text" ]
            [ p [] [ text "Dette nettstedet er laget for å dele informasjon om Eidjord i Høvåg og gårdsdriften som foregår her. Vi ønsker å formidle kunnskap om småskala landbruk, dyrehold og livet på landet i Agder." ]
            , div [ style "margin-top" "3rem", style "padding" "2rem", style "background" "#fff", style "box-shadow" "0 4px 20px rgba(0,0,0,0.05)" ]
                [ h3 [] [ text "Kontakt" ]
                , p [] [ text "Har du spørsmål om gården eller produktene våre?" ]
                , a [ href "mailto:post@eidjord.no", class "btn" ] [ text "Send oss en e-post" ]
                ]
            ]
        ]


viewNotFoundContent : Html Msg
viewNotFoundContent =
    div [ class "section-text", style "padding-top" "15vh" ]
        [ h1 [] [ text "404" ]
        , p [] [ text "Beklager, vi fant ikke siden du lette etter." ]
        , a [ href "/", class "btn" ] [ text "Gå hjem" ]
        ]



-- MAIN


main : Program () Model Msg
main =
    Browser.application
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        , onUrlChange = UrlChanged
        , onUrlRequest = LinkClicked
        }
