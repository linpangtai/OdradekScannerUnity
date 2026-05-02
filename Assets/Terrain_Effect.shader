Shader "Hidden/Terrain_Effect"
{
    Properties
    {
        _MainTex("Overlay Texture", 2D) = "white" {}  // 你要叠加的纹理
        _OverlayColor("Tint Color", Color) = (1, 1, 1, 1)  // 纹理的染色
        _Intensity("Intensity", Range(0, 1)) = 0.5            // 叠加强度
    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" }
        Cull Off ZWrite Off ZTest Always

        Pass
        {
            Name "TerrainEffectPass"

            HLSLPROGRAM
            #pragma vertex FullScreenTriangleVertex
            #pragma fragment Fragment

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                uint vertexID : SV_VertexID;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            Varyings FullScreenTriangleVertex(Attributes input)
            {
                Varyings output;
                output.positionCS = GetFullScreenTriangleVertexPosition(input.vertexID);
                output.uv = GetFullScreenTriangleTexCoord(input.vertexID);
                return output;
            }

            // 屏幕渲染结果（URP 自动传入）
            TEXTURE2D(_BlitTexture);
            SAMPLER(sampler_BlitTexture);

            // 你要叠加的纹理
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            float4 _OverlayColor;
            float _Intensity;

            float4 SampleColorTexture(float2 uv)
            {
                return SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv);
            }

            half4 Fragment(Varyings input) : SV_Target
            {
                // 1. 先获取屏幕渲染结果（背景）
                half4 screenColor = SAMPLE_TEXTURE2D(_BlitTexture, sampler_BlitTexture, input.uv);

                // 2. 采样你要叠加的纹理
                half4 overlayTex = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);

                // 3. 叠加纹理到屏幕上
                half4 finalColor = screenColor;
                finalColor.rgb += overlayTex.rgb * _OverlayColor.rgb * _Intensity;

                return finalColor;
            }
            ENDHLSL
        }
    }
}
